import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/utils/app_version.dart';

void main() {
  test('matches the version of pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('\nversion: $appVersion+'));
  });
}
