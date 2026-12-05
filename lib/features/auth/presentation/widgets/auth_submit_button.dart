import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/controllers/auth_form_controller.dart';

/// Main button of an auth form.
///
/// Disabled when [onPressed] is `null` (invalid form) or while a request is
/// running, in which case it shows a spinner. Only this button rebuilds when
/// the submission state changes, thanks to `select`.
class AuthSubmitButton extends ConsumerWidget {
  const AuthSubmitButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(
      authFormControllerProvider.select((state) => state is SubmitLoading),
    );
    return FilledButton(
      key: const Key('auth.submit'),
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: loading
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    );
  }
}
