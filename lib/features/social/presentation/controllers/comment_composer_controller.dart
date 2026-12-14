import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';

class CommentComposerController extends Notifier<SubmitState> {
  CommentComposerController(this.spotId);

  final String spotId;

  @override
  SubmitState build() => const SubmitInitial();

  Future<void> submit({required String text}) async {
    if (state is SubmitLoading) return;

    final author = ref.read(authStateProvider).value;
    if (author == null) {
      state = const SubmitFailure(PermissionFailure());
      return;
    }

    state = const SubmitLoading();
    final result = await ref.read(addCommentProvider)(
      spotId: spotId,
      author: author,
      text: text,
    );
    if (!ref.mounted) return;

    state = switch (result) {
      Success(:final value) => SubmitSuccess(value.id),
      Err(:final failure) => SubmitFailure(failure),
    };
  }

  void reset() {
    if (state is SubmitLoading) return;
    state = const SubmitInitial();
  }
}

final commentComposerControllerProvider = NotifierProvider.autoDispose
    .family<CommentComposerController, SubmitState, String>(
      CommentComposerController.new,
    );
