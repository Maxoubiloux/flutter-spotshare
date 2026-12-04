// Shared mocktail mocks.
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/network/connectivity_service.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

class MockSpotRepository extends Mock implements SpotRepository {}

class MockConnectivityService extends Mock implements ConnectivityService {}
