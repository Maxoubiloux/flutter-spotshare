import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';

void main() {
  final denied = FirebaseException(plugin: 'x', code: 'permission-denied');

  test('writes only when the document is missing', () async {
    var writes = 0;
    await writeOnce(exists: () async => true, write: () async => writes++);
    expect(writes, 0);
    await writeOnce(exists: () async => false, write: () async => writes++);
    expect(writes, 1);
  });

  test('accepts a refusal when an earlier write has just arrived', () async {
    final answers = [false, true];
    await writeOnce(
      exists: () async => answers.removeAt(0),
      write: () async => throw denied,
    );
    expect(answers, isEmpty);
  });

  test('reports a real refusal', () async {
    await expectLater(
      writeOnce(exists: () async => false, write: () async => throw denied),
      throwsA(denied),
    );
  });
}
