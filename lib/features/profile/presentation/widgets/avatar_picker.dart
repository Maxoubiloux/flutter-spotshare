import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/profile/presentation/controllers/avatar_controller.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/user_avatar.dart';

/// Current avatar with buttons to replace it from the camera or gallery.
class AvatarPicker extends ConsumerWidget {
  const AvatarPicker({super.key});

  void _onStateChanged(BuildContext context, SubmitState state) {
    final l10n = context.l10n;
    switch (state) {
      case SubmitSuccess():
        context.showInfo(l10n.profileSaved);
      case SubmitFailure(:final failure):
        context.showError(
          failure.toMessage(context),
          // A refused permission can only be granted again in the system
          // settings: offer a shortcut.
          action: _isRefusedPermission(failure)
              ? SnackBarAction(
                  label: l10n.mediaOpenSettings,
                  onPressed: openAppSettings,
                )
              : null,
        );
      case SubmitInitial() || SubmitLoading():
        break;
    }
  }

  static bool _isRefusedPermission(Failure failure) =>
      failure is PermissionFailure &&
      (failure.message == 'camera-denied' ||
          failure.message == 'gallery-denied');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      avatarControllerProvider,
      (_, next) => _onStateChanged(context, next),
    );
    final isLoading = ref.watch(
      avatarControllerProvider.select((state) => state is SubmitLoading),
    );
    final avatar = ref.watch(
      myProfileProvider.select(
        (profile) => (
          url: profile.value?.avatarUrl,
          name: profile.value?.displayName ?? '',
        ),
      ),
    );
    final l10n = context.l10n;
    void pick(PhotoSource source) =>
        ref.read(avatarControllerProvider.notifier).change(source);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: l10n.profileChangeAvatar,
          child: Stack(
            alignment: Alignment.center,
            children: [
              UserAvatar(url: avatar.url, name: avatar.name, radius: 48),
              if (isLoading) const CircularProgressIndicator(),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton.icon(
              key: const Key('profile.avatar.camera'),
              onPressed: isLoading ? null : () => pick(PhotoSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l10n.profileFromCamera),
            ),
            TextButton.icon(
              key: const Key('profile.avatar.gallery'),
              onPressed: isLoading ? null : () => pick(PhotoSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.profileFromGallery),
            ),
          ],
        ),
      ],
    );
  }
}
