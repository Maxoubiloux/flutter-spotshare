// Detects `build(` methods longer than a maximum number of lines.
//
// Usage:
//   dart run .claude/scripts/check_build_length.dart [dir=lib] [--max=80]
//
// Exit code 1 if at least one violation is found (CI-friendly).
// Only uses dart:io so it runs without any pub dependency.
import 'dart:io';

final _generated = RegExp(r'\.(g|freezed|drift|mocks|gr|config)\.dart$');
// Matches `Widget build(BuildContext context) {` and similar signatures.
final _buildSignature = RegExp(r'\bWidget\s+build\s*\(\s*BuildContext\s+\w+\s*\)\s*\{');

void main(List<String> args) {
  final dirArg = args.firstWhere((a) => !a.startsWith('--'), orElse: () => 'lib');
  final maxArg = args.firstWhere((a) => a.startsWith('--max='), orElse: () => '--max=80');
  final maxLines = int.parse(maxArg.split('=').last);

  final dir = Directory(dirArg);
  if (!dir.existsSync()) {
    stderr.writeln('Directory not found: $dirArg');
    exit(2);
  }

  final violations = <String>[];
  var scanned = 0;

  for (final entity in dir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (_generated.hasMatch(entity.path)) continue;
    scanned++;
    final source = entity.readAsStringSync();
    for (final match in _buildSignature.allMatches(source)) {
      final openBrace = match.end - 1;
      final closeBrace = _findMatchingBrace(source, openBrace);
      if (closeBrace == -1) continue;
      final startLine = _lineOf(source, match.start);
      final endLine = _lineOf(source, closeBrace);
      final length = endLine - startLine + 1;
      if (length > maxLines) {
        violations.add('${entity.path}:$startLine  build() = $length lines (max $maxLines)');
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('OK  $scanned files scanned, every build() <= $maxLines lines.');
    exit(0);
  }
  stdout.writeln('FAIL  ${violations.length} build() method(s) exceed $maxLines lines:');
  violations.forEach(stdout.writeln);
  stdout.writeln('-> Extract sub-trees into dedicated StatelessWidget classes.');
  exit(1);
}

int _lineOf(String source, int offset) => '\n'.allMatches(source.substring(0, offset)).length + 1;

/// Returns the offset of the `}` matching the `{` at [open], skipping strings and comments.
int _findMatchingBrace(String s, int open) {
  var depth = 0;
  var i = open;
  while (i < s.length) {
    final c = s[i];
    // Line comment.
    if (c == '/' && i + 1 < s.length && s[i + 1] == '/') {
      i = s.indexOf('\n', i);
      if (i == -1) return -1;
      continue;
    }
    // Block comment.
    if (c == '/' && i + 1 < s.length && s[i + 1] == '*') {
      i = s.indexOf('*/', i + 2);
      if (i == -1) return -1;
      i += 2;
      continue;
    }
    // String literals (single, double, triple). Interpolation braces are rare in build()
    // and balanced, so a simple skip is good enough here.
    if (c == '"' || c == "'") {
      final triple = s.startsWith(c * 3, i);
      final quote = triple ? c * 3 : c;
      var j = i + quote.length;
      while (j < s.length && !s.startsWith(quote, j)) {
        if (s[j] == r'\') j++;
        j++;
      }
      i = j + quote.length;
      continue;
    }
    if (c == '{') depth++;
    if (c == '}') {
      depth--;
      if (depth == 0) return i;
    }
    i++;
  }
  return -1;
}
