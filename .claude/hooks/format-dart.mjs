#!/usr/bin/env node
// PostToolUse hook: formats the .dart file Claude just edited with `dart format`.
// - Ignores generated files (*.g.dart, *.freezed.dart, *.drift.dart, *.mocks.dart, l10n output).
// - Never blocks Claude: any failure (dart missing, parse error) exits 0 silently.
import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';

const GENERATED = /\.(g|freezed|drift|mocks|gr|config)\.dart$/;

let raw = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (chunk) => (raw += chunk));
process.stdin.on('end', () => {
  try {
    const payload = JSON.parse(raw || '{}');
    const filePath = payload?.tool_input?.file_path ?? payload?.tool_response?.filePath;
    if (typeof filePath !== 'string') return;
    if (!filePath.endsWith('.dart') || GENERATED.test(filePath)) return;
    if (filePath.replace(/\\/g, '/').includes('/l10n/generated/')) return;
    if (!existsSync(filePath)) return;

    const result = spawnSync('dart', ['format', filePath], {
      shell: process.platform === 'win32', // dart is a .bat on Windows
      encoding: 'utf8',
      timeout: 25_000,
    });
    if (result.status !== 0 && result.stderr) {
      // Surface the problem to Claude without failing the tool call.
      process.stderr.write(`[format-dart] ${result.stderr.trim()}\n`);
    }
  } catch {
    // Swallow everything: formatting is best-effort.
  }
  process.exit(0);
});
