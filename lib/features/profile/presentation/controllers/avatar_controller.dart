import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/presentation/media_providers.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

/// Takes or picks a new avatar and uploads it.
///
/// Separate from [EditProfileController]: the avatar is saved right away,
/// without closing the form nor blocking its "Save" button.
class AvatarController extends Notifier<SubmitState> {
  /// An avatar is shown at most ~100 dp wide: 512 px is plenty, and the
  /// upload stays small (a few dozen KB instead of a few MB).
  static const maxWidth = 512;

  @override
  SubmitState build() => const SubmitInitial();

  Future<void> change(PhotoSource source) async {
    if (state is SubmitLoading) return;
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) {
      state = const SubmitFailure(PermissionFailure());
      return;
    }
    // Read before any `await`: the page may close in the meantime.
    final pickPhoto = ref.read(pickPhotoProvider);
    final changeAvatar = ref.read(changeAvatarProvider);
    final media = ref.read(mediaRepositoryProvider);

    state = const SubmitLoading();
    final picked = await pickPhoto(source, maxWidth: maxWidth);
    switch (picked) {
      case Err(:final failure):
        if (ref.mounted) state = SubmitFailure(failure);
      case Success(value: null):
        // Cancelled by the user: not an error.
        if (ref.mounted) state = const SubmitInitial();
      case Success(value: final photo?):
        final result = await changeAvatar(uid: uid, localPath: photo.path);
        // The local copy is no longer needed once uploaded (or failed).
        await media.deleteLocal(photo.path);
        if (!ref.mounted) return;
        state = switch (result) {
          Success(:final value) => SubmitSuccess(value),
          Err(:final failure) => SubmitFailure(failure),
        };
    }
  }
}

final avatarControllerProvider =
    NotifierProvider.autoDispose<AvatarController, SubmitState>(
      AvatarController.new,
    );
