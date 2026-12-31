import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/repositories/share_gateway.dart';
import 'package:spotshare/features/social/domain/usecases/build_share_payload.dart';
import 'package:spotshare/features/social/domain/usecases/share_spot.dart';

import '../../../../helpers/fixtures.dart';

class _MockGateway extends Mock implements ShareGateway {}

void main() {
  test('refuses a spot that is not on the server yet', () async {
    final gateway = _MockGateway();
    final result =
        await ShareSpot(gateway, const BuildSharePayload(host: 'spots.test'))(
          fakeSpot.copyWith(isPendingSync: true),
          subject: '',
          message: (_, _) => '',
        );

    expect(result, isA<Err<void>>());
    verifyZeroInteractions(gateway);
  });
}
