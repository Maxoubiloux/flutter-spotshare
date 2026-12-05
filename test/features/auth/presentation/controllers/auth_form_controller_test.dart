import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/controllers/auth_form_controller.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late ProviderContainer container;
  late List<SubmitState> states;

  setUp(() {
    repository = MockAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    states = [];
    container.listen(
      authFormControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
  });

  AuthFormController controller() =>
      container.read(authFormControllerProvider.notifier);

  void stubSignIn(Result<AppUser> result) => when(
    () => repository.signInWithEmail(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  test('emits loading then success', () async {
    stubSignIn(const Success(fakeUser));

    await controller().signIn(
      email: 'alice@spotshare.app',
      password: '12345678',
    );

    expect(states, [
      isA<SubmitInitial>(),
      isA<SubmitLoading>(),
      isA<SubmitSuccess>(),
    ]);
  });

  test('emits loading then failure', () async {
    stubSignIn(const Err(AuthFailure('invalid-credential')));

    await controller().signIn(
      email: 'alice@spotshare.app',
      password: '12345678',
    );

    expect(states, [
      isA<SubmitInitial>(),
      isA<SubmitLoading>(),
      isA<SubmitFailure>().having(
        (s) => s.failure.message,
        'message',
        'invalid-credential',
      ),
    ]);
  });

  test('exposes a validation failure without calling the repository', () async {
    await controller().sendReset('not-an-email');

    expect(states.last, isA<SubmitFailure>());
    verifyZeroInteractions(repository);
  });

  test('ignores a second submit while loading', () async {
    stubSignIn(const Success(fakeUser));

    await Future.wait([
      controller().signIn(email: 'alice@spotshare.app', password: '12345678'),
      controller().signIn(email: 'alice@spotshare.app', password: '12345678'),
    ]);

    verify(
      () => repository.signInWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).called(1);
  });
}
