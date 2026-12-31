import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/usecases/update_spot.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  test('requires an id', () async {
    final result = await UpdateSpot(MockSpotRepository())(validDraft);

    expect((result as Err<Spot>).failure, isA<NotFoundFailure>());
  });
}
