import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/deeplink/deep_link_parser.dart';

void main() {
  String? parse(String link) =>
      parseDeepLink(Uri.parse(link), host: 'spots.test');

  test('parses https link', () {
    expect(parse('https://spots.test/spot/abc-1'), '/spot/abc-1');
  });

  test('parses custom scheme link', () {
    expect(parse('spotshare://spot/abc-1'), '/spot/abc-1');
  });

  test('returns null for unknown host', () {
    expect(parse('https://evil.test/spot/abc'), isNull);
    // Not encrypted: never a link of ours.
    expect(parse('http://spots.test/spot/abc'), isNull);
  });

  test('returns null for unsupported path', () {
    for (final link in [
      'https://spots.test/',
      'https://spots.test/spot',
      'https://spots.test/spot/new',
      'https://spots.test/spot/abc/edit',
      'https://spots.test/profile/abc',
      'https://spots.test/spot/a%2Fb',
      'spotshare://settings',
      'spotshare://spot/new',
    ]) {
      expect(parse(link), isNull, reason: link);
    }
  });
}
