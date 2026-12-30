import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/router/app_shell.dart';
import 'package:spotshare/core/router/auth_redirect.dart';
import 'package:spotshare/core/router/placeholder_page.dart';
import 'package:spotshare/core/router/router_refresh.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:spotshare/features/auth/presentation/pages/login_page.dart';
import 'package:spotshare/features/auth/presentation/pages/register_page.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_page.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/spot_detail/presentation/pages/fullscreen_gallery_page.dart';
import 'package:spotshare/features/spot_detail/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';

/// The application router.
///
/// Not `autoDispose`: it lives as long as the app. It does not `watch` the
/// session (that would recreate the router and lose the navigation stack);
/// it reads it in `redirect` and is refreshed by [RouterRefresh].
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh(ref);
  final router = GoRouter(
    initialLocation: Routes.feed,
    refreshListenable: refresh,
    redirect: (context, state) =>
        computeRedirect(auth: ref.read(authStateProvider), location: state.uri),
    routes: _routes,
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// Builds a temporary page titled with the route path.
/// Each ticket replaces its own `_placeholder` with the real page.
GoRouterWidgetBuilder _placeholder(String title) =>
    (context, state) => PlaceholderPage(title: title);

final _routes = <RouteBase>[
  // Public routes (F10).
  GoRoute(path: Routes.login, builder: (context, state) => const LoginPage()),
  GoRoute(
    path: Routes.register,
    builder: (context, state) => const RegisterPage(),
  ),
  GoRoute(
    path: Routes.forgotPassword,
    builder: (context, state) => const ForgotPasswordPage(),
  ),

  // Tab shell: feed (F20), map (F22), profile (F11 / F17).
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        AppShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: Routes.feed,
            builder: (context, state) => const FeedPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: Routes.map,
            builder: (context, state) => const MapPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: Routes.profile,
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
    ],
  ),

  // Full-screen pages, outside the shell.
  GoRoute(
    path: Routes.profileEdit,
    builder: (context, state) => const EditProfilePage(),
  ),
  GoRoute(path: Routes.settings, builder: _placeholder(Routes.settings)),
  // Declared BEFORE `/spot/:id`, otherwise "new" would be read as an id.
  GoRoute(
    path: Routes.spotNew,
    builder: (context, state) => const SpotEditorPage(),
  ),
  GoRoute(
    path: Routes.spotPattern,
    builder: (context, state) {
      final extra = state.extra;
      return SpotDetailPage(
        spotId: state.pathParameters['id']!,
        heroSource: extra is String ? extra : 'feed',
      );
    },
    routes: [
      GoRoute(
        path: Routes.spotEditSegment,
        builder: (context, state) =>
            SpotEditorPage(spotId: state.pathParameters['id']),
      ),
      GoRoute(
        path: Routes.spotGallerySegment,
        // Full-screen modal (slides up, close button instead of back arrow).
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final index = int.tryParse(state.uri.queryParameters['i'] ?? '') ?? 0;
          final extra = state.extra;
          return MaterialPage(
            key: state.pageKey,
            fullscreenDialog: true,
            child: FullscreenGalleryPage(
              spotId: id,
              initialIndex: index,
              heroSource: extra is String ? extra : 'feed',
            ),
          );
        },
      ),
    ],
  ),
];
