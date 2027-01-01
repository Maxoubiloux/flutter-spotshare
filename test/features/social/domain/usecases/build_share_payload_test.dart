import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/social/domain/usecases/build_share_payload.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  test('builds https uri with spot id', () {
    final payload = const BuildSharePayload(host: 'spots.test')(
      fakeSpot.copyWith(id: 'abc', title: 'Café'),
      subject: 'Sujet',
      message: (spot, uri) => '${spot.title} $uri',
    );

    expect(payload.uri, Uri.parse('https://spots.test/spot/abc'));
    expect(payload.text, 'Café https://spots.test/spot/abc');
    expect(payload.subject, 'Sujet');
  });
}
