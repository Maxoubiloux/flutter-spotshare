import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/utils/debouncer.dart';

void main() {
  test('runs only the last action after the delay', () {
    fakeAsync((async) {
      final debouncer = Debouncer(const Duration(milliseconds: 300));
      final calls = <String>[];

      debouncer.run(() => calls.add('a'));
      async.elapse(const Duration(milliseconds: 100));
      debouncer.run(() => calls.add('b'));
      async.elapse(const Duration(milliseconds: 100));
      debouncer.run(() => calls.add('c'));

      async.elapse(const Duration(milliseconds: 299));
      expect(calls, isEmpty);

      async.elapse(const Duration(milliseconds: 1));
      expect(calls, ['c']);
    });
  });

  test('dispose cancels the pending action', () {
    fakeAsync((async) {
      final debouncer = Debouncer(const Duration(milliseconds: 300));
      var called = false;

      debouncer
        ..run(() => called = true)
        ..dispose();
      async.elapse(const Duration(seconds: 1));

      expect(called, isFalse);
    });
  });
}
