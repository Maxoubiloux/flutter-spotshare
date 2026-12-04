import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/auth_redirect.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';

void main() {
  const user = AppUser(uid: 'u1', email: 'u1@test.dev');
  const signedOut = AsyncData<AppUser?>(null);
  const signedIn = AsyncData<AppUser?>(user);

  test('redirects to login with from when signed out on a private route', () {
    final target = computeRedirect(
      auth: signedOut,
      location: Uri.parse(Routes.spot('abc')),
    );

    final uri = Uri.parse(target!);
    expect(uri.path, Routes.login);
    expect(uri.queryParameters['from'], '/spot/abc');
    // The location is encoded in the query string.
    expect(target, '/login?from=%2Fspot%2Fabc');
  });

  test('does not redirect while auth is loading', () {
    expect(
      computeRedirect(
        auth: const AsyncLoading<AppUser?>(),
        location: Uri.parse(Routes.feed),
      ),
      isNull,
    );
  });

  test('redirects signed-in user away from login to from parameter', () {
    expect(
      computeRedirect(
        auth: signedIn,
        location: Uri.parse('${Routes.login}?from=${Routes.spot('abc')}'),
      ),
      '/spot/abc',
    );
  });

  test('redirects signed-in user from login to feed by default', () {
    expect(
      computeRedirect(auth: signedIn, location: Uri.parse(Routes.login)),
      Routes.feed,
    );
  });

  test('ignores an external from parameter', () {
    for (final from in ['https://evil.example', '//evil.example']) {
      final location = Uri(path: Routes.login, queryParameters: {'from': from});
      expect(computeRedirect(auth: signedIn, location: location), Routes.feed);
    }
  });

  test('does not redirect a signed-out user on a public route', () {
    expect(
      computeRedirect(auth: signedOut, location: Uri.parse(Routes.register)),
      isNull,
    );
  });

  test('does not redirect a signed-in user on a private route', () {
    expect(
      computeRedirect(auth: signedIn, location: Uri.parse(Routes.map)),
      isNull,
    );
  });

  test('treats an auth error as signed out', () {
    final target = computeRedirect(
      auth: AsyncError<AppUser?>(Exception('boom'), StackTrace.empty),
      location: Uri.parse(Routes.feed),
    );
    expect(Uri.parse(target!).path, Routes.login);
  });
}
