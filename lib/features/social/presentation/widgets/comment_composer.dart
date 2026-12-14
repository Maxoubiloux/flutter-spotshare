import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/presentation/controllers/comment_composer_controller.dart';

class CommentComposer extends ConsumerStatefulWidget {
  const CommentComposer({required this.spotId, super.key});

  final String spotId;

  @override
  ConsumerState<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends ConsumerState<CommentComposer> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = commentComposerControllerProvider(widget.spotId);
    final state = ref.watch(provider);
    final loading = state is SubmitLoading;
    final signedIn = ref.watch(currentUserIdProvider) != null;
    ref.listen(provider, (_, next) {
      if (next is SubmitSuccess) _text.clear();
    });

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _text,
              enabled: signedIn && !loading,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: context.l10n.commentsHint,
                errorText: state is SubmitFailure
                    ? state.failure.toMessage(context)
                    : null,
              ),
              onChanged: (_) => ref.read(provider.notifier).reset(),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _text,
            builder: (context, value, _) => IconButton(
              tooltip: context.l10n.commentsSend,
              onPressed: signedIn && !loading && value.text.trim().isNotEmpty
                  ? () => ref.read(provider.notifier).submit(text: value.text)
                  : null,
              icon: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ),
        ],
      ),
    );
  }
}
