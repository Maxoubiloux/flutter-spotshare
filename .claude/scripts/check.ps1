# Full quality pipeline (Windows PowerShell 5.1+ / pwsh).
# Usage: powershell -ExecutionPolicy Bypass -File .claude/scripts/check.ps1 [-Fast]   (-Fast = skip coverage & functions)
param([switch]$Fast)

$failed = New-Object System.Collections.Generic.List[string]

function Invoke-Step([string]$Name, [scriptblock]$Cmd) {
  Write-Host ""
  Write-Host "==> $Name"
  & $Cmd
  if ($LASTEXITCODE -eq 0) { Write-Host "    OK" } else { Write-Host "    FAIL"; $failed.Add($Name) }
}

if (-not (Test-Path pubspec.yaml)) {
  Write-Host "pubspec.yaml not found: run /bootstrap first (or cd to the Flutter project root)."
  exit 2
}

Invoke-Step "pub get" { flutter pub get }
if (Select-String -Path pubspec.yaml -Pattern "build_runner" -Quiet) {
  Invoke-Step "build_runner" { dart run build_runner build --delete-conflicting-outputs }
}
if (Test-Path l10n.yaml) { Invoke-Step "gen-l10n" { flutter gen-l10n } }
Invoke-Step "format" { dart format --output=none --set-exit-if-changed lib test }
Invoke-Step "analyze" { flutter analyze --fatal-infos }
Invoke-Step "build() <= 80" { dart run .claude/scripts/check_build_length.dart lib }
if ($Fast) {
  Invoke-Step "tests" { flutter test }
} else {
  Invoke-Step "tests+coverage" { flutter test --coverage }
  if (Test-Path functions/package.json) {
    Invoke-Step "functions lint" { npm --prefix functions run lint }
    Invoke-Step "functions build" { npm --prefix functions run build }
    Invoke-Step "functions test" { npm --prefix functions test }
  }
  # Optional: needs the Firebase CLI, Java 21+ and `npm ci` in rules-test.
  if (-not (Get-Command firebase -ErrorAction SilentlyContinue) -or -not (Test-Path rules-test/node_modules)) {
    Write-Host "`n==> security rules: SKIPPED (Firebase CLI or rules-test/node_modules missing)"
  } elseif (Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue) {
    Write-Host "`n==> security rules: SKIPPED (port 8080 in use: stop the running emulators first)"
  } else {
    Invoke-Step "security rules" {
      firebase emulators:exec --project demo-spotshare --only firestore,storage "npm --prefix rules-test test"
    }
    # On Windows the CLI can leave its Firestore emulator running: stop that one only.
    Get-CimInstance Win32_Process -Filter "Name='java.exe'" |
      Where-Object { $_.CommandLine -like '*cloud-firestore-emulator*--project_id demo-spotshare*' } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  }
}

Write-Host ""
if ($failed.Count -eq 0) { Write-Host "ALL CHECKS PASSED" }
else { Write-Host ("FAILED: " + ($failed -join ", ")); exit 1 }
