import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/domain/usecases/update_profile.dart';
import 'package:spotshare/features/profile/presentation/controllers/edit_profile_controller.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

import '../../../../helpers/fixtures.dart';

class MockUpdateProfile extends Mock implements UpdateProfile {}

void main() {
  late MockUpdateProfile updateProfile;

  setUp(() => updateProfile = MockUpdateProfile());

  ProviderContainer containerFor(AppUser? user) {
    final container = ProviderContainer.test(
      overrides: [
        authStateProvider.overrideWithValue(AsyncData(user)),
        updateProfileProvider.overrideWithValue(updateProfile),
      ],
    );
    return container;
  }

  test('emits loading then success on save', () async {
    final container = containerFor(fakeUser);
    final states = <SubmitState>[];
    container.listen(
      editProfileControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
    when(() => updateProfile('u1', displayName: 'Alice', bio: 'Hi'))
        .thenAnswer((_) async => const Success<void>(null));

    await container
        .read(editProfileControllerProvider.notifier)
        .save(displayName: 'Alice', bio: 'Hi');

    expect(states, [
      isA<SubmitInitial>(),
      isA<SubmitLoading>(),
      isA<SubmitSuccess>(),
    ]);
  });

  test('exposes the failure returned by the use case', () async {
    final container = containerFor(fakeUser);
    container.listen(editProfileControllerProvider, (_, _) {});
    when(() => updateProfile('u1', displayName: 'Alice', bio: 'x' * 281))
        .thenAnswer((_) async => const Err(ValidationFailure('bio-too-long')));

    await container
        .read(editProfileControllerProvider.notifier)
        .save(displayName: 'Alice', bio: 'x' * 281);

    expect(
      container.read(editProfileControllerProvider),
      isA<SubmitFailure>().having(
        (state) => state.failure,
        'failure',
        isA<ValidationFailure>(),
      ),
    );
  });

  test('requires a signed-in user', () async {
    final container = containerFor(null);
    container.listen(editProfileControllerProvider, (_, _) {});

    await container
        .read(editProfileControllerProvider.notifier)
        .save(displayName: 'Alice', bio: '');

    expect(container.read(editProfileControllerProvider), isA<SubmitFailure>());
    verifyZeroInteractions(updateProfile);
  });
}
