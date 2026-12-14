// Shared mocktail mocks.
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/network/connectivity_service.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSpotRepository extends Mock implements SpotRepository {}

class MockConnectivityService extends Mock implements ConnectivityService {}

class MockProfileRepository extends Mock implements ProfileRepository {}
