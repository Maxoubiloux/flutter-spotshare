import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/controllers/profile_bootstrapper.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late StreamController<AppUser?> session;
  late MockProfileRepository repository;
  late ProviderContainer container;

  setUpAll(() => registerFallbackValue(fakeUser));

  setUp(() {
    session = StreamController<AppUser?>();
    repository = MockProfileRepository();
    when(() => repository.ensureProfile(any()))
        .thenAnswer((_) async => const Success<void>(null));
    final auth = MockAuthRepository();
    when(auth.authStateChanges).thenAnswer((_) => session.stream);
    container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(repository),
      ],
    );
    // Listened like `SpotShareApp` does: Riverpod 3 pauses a provider that
    // nobody listens to, and with it its `ref.listen`.
    container.listen(profileBootstrapperProvider, (_, _) {});
  });

  tearDown(() => session.close());

  Future<void> emit(AppUser? user) async {
    session.add(user);
    await pumpEventQueue();
  }

  test('ensures the profile when a user signs in', () async {
    await emit(null);
    verifyNever(() => repository.ensureProfile(any()));

    await emit(fakeUser);
    verify(() => repository.ensureProfile(fakeUser)).called(1);
  });

  test('ignores a token refresh but reacts to a new name', () async {
    const withoutName = AppUser(uid: 'u1', email: 'alice@spotshare.app');
    await emit(withoutName);
    await emit(withoutName);
    await emit(withoutName.copyWith(displayName: 'Alice'));

    verify(() => repository.ensureProfile(withoutName)).called(1);
    verify(
      () =>
          repository.ensureProfile(withoutName.copyWith(displayName: 'Alice')),
    ).called(1);
  });
}
