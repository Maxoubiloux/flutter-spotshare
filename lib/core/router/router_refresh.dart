import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';

/// Tells go_router to re-run its `redirect` whenever the session changes
/// (sign-in, sign-out, token expiry).
///
/// The router itself is created once; this listenable is what makes it
/// react to a sign-out without being rebuilt.
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Ref ref) {
    ref.listen(authStateProvider, (_, _) => notifyListeners());
  }
}
