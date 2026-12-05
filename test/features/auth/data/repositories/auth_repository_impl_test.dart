import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:spotshare/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';

class _MockDataSource extends Mock implements FirebaseAuthDataSource {}

class _MockGoogleSignIn extends Mock implements GoogleSignIn {}

void main() {
  group('with a mocked data source (error mapping)', () {
    late _MockDataSource dataSource;
    late AuthRepositoryImpl repository;

    setUp(() {
      dataSource = _MockDataSource();
      repository = AuthRepositoryImpl(dataSource);
    });

    Future<Failure> signInFailure(Exception error) async {
      when(() => dataSource.signInWithEmail(any(), any())).thenThrow(error);
      final result = await repository.signInWithEmail(
        email: 'alice@spotshare.app',
        password: '12345678',
      );
      return (result as Err).failure;
    }

    test('maps invalid-credential to AuthFailure', () async {
      final failure = await signInFailure(
        FirebaseAuthException(code: 'invalid-credential'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.message, 'invalid-credential');
    });

    test('maps legacy wrong-password to invalid-credential', () async {
      final failure = await signInFailure(
        FirebaseAuthException(code: 'wrong-password'),
      );

      expect(failure.message, 'invalid-credential');
    });

    test('maps network-request-failed to NetworkFailure', () async {
      final failure = await signInFailure(
        FirebaseAuthException(code: 'network-request-failed'),
      );

      expect(failure, isA<NetworkFailure>());
    });

    test('maps any other exception to UnknownFailure', () async {
      final failure = await signInFailure(Exception('boom'));

      expect(failure, isA<UnknownFailure>());
    });

    test('maps a cancelled Google picker to AuthFailure cancelled', () async {
      when(dataSource.signInWithGoogle).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );

      final result = await repository.signInWithGoogle();

      expect((result as Err).failure.message, 'cancelled');
    });
  });

  group('with firebase_auth_mocks (session)', () {
    late MockFirebaseAuth auth;
    late _MockGoogleSignIn googleSignIn;
    late AuthRepositoryImpl repository;

    setUp(() {
      auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'u1', email: 'alice@spotshare.app'),
      );
      googleSignIn = _MockGoogleSignIn();
      when(googleSignIn.initialize).thenAnswer((_) async {});
      when(googleSignIn.signOut).thenAnswer((_) async {});
      repository = AuthRepositoryImpl(
        FirebaseAuthDataSource(auth, googleSignIn),
      );
    });

    test('emits AppUser on authStateChanges after sign in', () async {
      final events = repository.authStateChanges();

      final result = await repository.signInWithEmail(
        email: 'alice@spotshare.app',
        password: '12345678',
      );

      expect(result, isA<Success<AppUser>>());
      await expectLater(
        events,
        emitsThrough(
          isA<AppUser>()
              .having((u) => u.uid, 'uid', 'u1')
              .having((u) => u.email, 'email', 'alice@spotshare.app'),
        ),
      );
    });

    test('emits null on authStateChanges after sign out', () async {
      await repository.signInWithEmail(
        email: 'alice@spotshare.app',
        password: '12345678',
      );
      final events = repository.authStateChanges();

      final result = await repository.signOut();

      expect(result, isA<Success<void>>());
      await expectLater(events, emitsThrough(isNull));
      verify(googleSignIn.signOut).called(1);
    });

    test('signs out of Firebase even if Google sign-out fails', () async {
      when(googleSignIn.initialize).thenThrow(Exception('not configured'));
      await repository.signInWithEmail(
        email: 'alice@spotshare.app',
        password: '12345678',
      );

      final result = await repository.signOut();

      expect(result, isA<Success<void>>());
      expect(auth.currentUser, isNull);
    });

    test('sign up stores the display name', () async {
      final result = await repository.signUpWithEmail(
        email: 'bob@spotshare.app',
        password: '12345678',
        displayName: 'Bob',
      );

      expect((result as Success<AppUser>).value.displayName, 'Bob');
    });
  });
}
