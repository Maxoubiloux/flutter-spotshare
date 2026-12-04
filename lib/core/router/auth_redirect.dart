import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';

/// Decides where the router must send the user, given the session state
/// and the requested [location]. Returns `null` to stay on [location].
///
/// Kept as a pure function (no `BuildContext`, no `GoRouter`) so that every
/// case can be unit tested without pumping a widget.
String? computeRedirect({
  required AsyncValue<AppUser?> auth,
  required Uri location,
}) {
  // Session not known yet: do not move, the router is refreshed when it is.
  if (auth.isLoading) return null;

  // An auth error is treated as signed out.
  final signedIn = auth.value != null;
  final isPublic = Routes.public.contains(location.path);

  if (!signedIn && !isPublic) {
    // Remember the requested page to come back to it after login
    // (deep links). `Uri` takes care of the encoding.
    return Uri(
      path: Routes.login,
      queryParameters: {'from': location.toString()},
    ).toString();
  }

  if (signedIn && isPublic) {
    final from = location.queryParameters['from'];
    // Only an internal path: never redirect to an external URL
    // (`//host` would be read as another site).
    if (from != null && from.startsWith('/') && !from.startsWith('//')) {
      return from;
    }
    return Routes.feed;
  }

  return null;
}
