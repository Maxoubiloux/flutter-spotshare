import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/auth/presentation/controllers/auth_form_controller.dart';

extension AuthFailureListener on WidgetRef {
  /// Shows a translated snackbar when an auth submission fails.
  ///
  /// Call it from `build` (like any `ref.listen`). A cancelled Google picker
  /// is a user choice, not an error: nothing is shown.
  void listenAuthFailures(BuildContext context) {
    listen(authFormControllerProvider, (_, next) {
      if (next case SubmitFailure(:final failure)) {
        if (failure is AuthFailure && failure.message == 'cancelled') return;
        context.showError(failure.toMessage(context));
      }
    });
  }
}
