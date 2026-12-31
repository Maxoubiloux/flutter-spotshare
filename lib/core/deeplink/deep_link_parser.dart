// Pure Dart.

/// Domain of the shared links (Firebase Hosting). Android and iOS declare
/// the same one in their manifests.
const deepLinkHost = String.fromEnvironment(
  'DEEP_LINK_HOST',
  defaultValue: 'esgi-spotshare.web.app',
);

/// Turns `https://<host>/spot/<id>` or `spotshare://spot/<id>` into the
/// route path `/spot/<id>`; `null` for any other link.
///
/// A link comes from outside the app: only the exact expected shape is
/// accepted, never an arbitrary route.
String? parseDeepLink(Uri uri, {required String host}) {
  final segments = switch (uri.scheme) {
    'https' when uri.host == host => uri.pathSegments,
    // `spotshare://spot/42`: "spot" is read as the host of the URI.
    'spotshare' => [uri.host, ...uri.pathSegments],
    _ => const <String>[],
  };
  if (segments case ['spot', final id]
      // "new" is the creation form (`/spot/new`), not a spot.
      when id != 'new' && _validId.hasMatch(id)) {
    return '/spot/$id';
  }
  return null;
}

final _validId = RegExp(r'^[A-Za-z0-9_-]+$');
