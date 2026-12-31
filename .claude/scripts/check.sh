#!/usr/bin/env bash
# Full quality pipeline (macOS / Linux / Git Bash).
# Usage: bash .claude/scripts/check.sh [--fast]   (--fast = skip coverage & functions)
set -uo pipefail

FAST=0
[[ "${1:-}" == "--fast" ]] && FAST=1
FAILED=()

step() {
  local name="$1"; shift
  echo ""
  echo "==> $name"
  if "$@"; then echo "    OK"; else echo "    FAIL"; FAILED+=("$name"); fi
}

if [[ ! -f pubspec.yaml ]]; then
  echo "pubspec.yaml not found: run /bootstrap first (or cd to the Flutter project root)."
  exit 2
fi

step "pub get"           flutter pub get
if grep -q "build_runner" pubspec.yaml; then
  step "build_runner"    dart run build_runner build --delete-conflicting-outputs
fi
if [[ -f l10n.yaml ]]; then
  step "gen-l10n"        flutter gen-l10n
fi
step "format"            dart format --output=none --set-exit-if-changed lib test
step "analyze"           flutter analyze --fatal-infos
step "build() <= 80"     dart run .claude/scripts/check_build_length.dart lib
if [[ $FAST -eq 1 ]]; then
  step "tests"           flutter test
else
  step "tests+coverage"  flutter test --coverage
  if [[ -f functions/package.json ]]; then
    step "functions lint"  npm --prefix functions run lint
    step "functions build" npm --prefix functions run build
    step "functions test"  npm --prefix functions test
  fi
  # Optional: needs the Firebase CLI, Java 21+ and `npm ci` in rules-test.
  if command -v firebase >/dev/null && [[ -d rules-test/node_modules ]]; then
    step "security rules"  firebase emulators:exec --project demo-spotshare \
      --only firestore,storage "npm --prefix rules-test test"
  else
    echo ""
    echo "==> security rules: SKIPPED (Firebase CLI or rules-test/node_modules missing)"
  fi
fi

echo ""
if [[ ${#FAILED[@]} -eq 0 ]]; then
  echo "ALL CHECKS PASSED"
else
  echo "FAILED: ${FAILED[*]}"
  exit 1
fi
