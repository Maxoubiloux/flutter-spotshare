import 'dart:async';

/// Emits `combine(a, b)` each time [first] or [second] emits, once both
/// have emitted. Used to add the pending offline actions to server data.
Stream<R> combineStreams<A, B, R>(
  Stream<A> first,
  Stream<B> second,
  R Function(A a, B b) combine,
) => Stream.multi((listener) {
  // Records tell "not received yet" (null) from "received null".
  (A,)? a;
  (B,)? b;

  void emit() {
    if ((a, b) case ((final lastA,), (final lastB,))) {
      listener.add(combine(lastA, lastB));
    }
  }

  final firstSub = first.listen((value) {
    a = (value,);
    emit();
  }, onError: listener.addError);
  final secondSub = second.listen((value) {
    b = (value,);
    emit();
  }, onError: listener.addError);
  listener.onCancel = () async {
    await firstSub.cancel();
    await secondSub.cancel();
  };
});
