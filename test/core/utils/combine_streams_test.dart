import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/utils/combine_streams.dart';

void main() {
  test('waits for both streams, then emits on each change', () async {
    final a = StreamController<int?>();
    final b = StreamController<String>();
    final events = <String>[];
    final sub = combineStreams(
      a.stream,
      b.stream,
      (x, y) => '$x$y',
    ).listen(events.add);

    // `null` is a real value, not "nothing received yet".
    a.add(null);
    await pumpEventQueue();
    expect(events, isEmpty);
    b.add('x');
    await pumpEventQueue();
    a.add(2);
    await pumpEventQueue();
    expect(events, ['nullx', '2x']);

    await sub.cancel();
    expect(a.hasListener, isFalse);
    expect(b.hasListener, isFalse);
    await a.close();
    await b.close();
  });
}
