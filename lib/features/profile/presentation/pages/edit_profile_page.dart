import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';
import 'package:spotshare/features/auth/presentation/widgets/display_name_field.dart';
import 'package:spotshare/features/profile/domain/value_objects/bio.dart';
import 'package:spotshare/features/profile/presentation/controllers/edit_profile_controller.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/avatar_picker.dart';
import 'package:spotshare/features/profile/presentation/widgets/bio_field.dart';

/// Edition of the avatar, the display name and the bio.
///
/// The text controllers are ephemeral form state, hence a `State`; the
/// submission itself goes through [EditProfileController].
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  static const maxWidth = 480.0;

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _displayName;
  late final TextEditingController _bio;

  @override
  void initState() {
    super.initState();
    // Read once: the fields must not be overwritten while the user types.
    final profile = ref.read(myProfileProvider).value;
    _displayName = TextEditingController(text: profile?.displayName);
    _bio = TextEditingController(text: profile?.bio);
  }

  @override
  void dispose() {
    _displayName.dispose();
    _bio.dispose();
    super.dispose();
  }

  bool get _isValid =>
      DisplayName.validate(_displayName.text) == null &&
      Bio.validate(_bio.text) == null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(editProfileControllerProvider.notifier)
        .save(displayName: _displayName.text, bio: _bio.text);
  }

  void _onSubmitChanged(SubmitState state) {
    switch (state) {
      case SubmitSuccess():
        context.showInfo(context.l10n.profileSaved);
        context.pop();
      case SubmitFailure(:final failure):
        context.showError(failure.toMessage(context));
      case SubmitInitial() || SubmitLoading():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(editProfileControllerProvider, (_, next) {
      _onSubmitChanged(next);
    });
    final spacing = context.spacing;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileEdit)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(spacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: EditProfilePage.maxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: spacing.md,
                children: [
                  const AvatarPicker(),
                  Form(
                    key: _formKey,
                    child: Column(
                      spacing: spacing.md,
                      children: [
                        DisplayNameField(controller: _displayName),
                        BioField(controller: _bio),
                      ],
                    ),
                  ),
                  ListenableBuilder(
                    listenable: Listenable.merge([_displayName, _bio]),
                    builder: (context, _) =>
                        _SaveButton(onPressed: _isValid ? _save : null),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Disabled while the form is invalid or a save is running.
class _SaveButton extends ConsumerWidget {
  const _SaveButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaving = ref.watch(
      editProfileControllerProvider.select((state) => state is SubmitLoading),
    );
    return FilledButton(
      key: const Key('profile.save'),
      onPressed: isSaving ? null : onPressed,
      child: isSaving
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(context.l10n.commonSave),
    );
  }
}
