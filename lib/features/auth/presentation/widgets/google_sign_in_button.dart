import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/controllers/auth_form_controller.dart';

/// "Continue with Google" (OAuth). Disabled while any auth request runs.
class GoogleSignInButton extends ConsumerWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(
      authFormControllerProvider.select((state) => state is SubmitLoading),
    );
    return OutlinedButton.icon(
      key: const Key('auth.google'),
      onPressed: loading
          ? null
          : () => ref
                .read(authFormControllerProvider.notifier)
                .signInWithGoogle(),
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      icon: const Icon(Icons.g_mobiledata, size: 32),
      label: Text(context.l10n.authWithGoogle),
    );
  }
}
