import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

/// Submission state of the "Edit profile" form (name and bio).
class EditProfileController extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitInitial();

  Future<void> save({required String displayName, required String bio}) async {
    // Ignore a second tap while a request is running.
    if (state is SubmitLoading) return;
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) {
      state = const SubmitFailure(PermissionFailure());
      return;
    }

    state = const SubmitLoading();
    final result = await ref.read(updateProfileProvider)(
      uid,
      displayName: displayName,
      bio: bio,
    );
    // The page may have been closed during the request.
    if (!ref.mounted) return;
    state = switch (result) {
      Success() => const SubmitSuccess(),
      Err(:final failure) => SubmitFailure(failure),
    };
  }
}

/// `autoDispose`: the state resets when the edit page is closed.
final editProfileControllerProvider =
    NotifierProvider.autoDispose<EditProfileController, SubmitState>(
      EditProfileController.new,
    );
