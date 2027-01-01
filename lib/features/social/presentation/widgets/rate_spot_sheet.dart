import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/domain/usecases/rate_spot.dart';
import 'package:spotshare/features/social/presentation/controllers/rate_controller.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/star_picker.dart';

/// Bottom sheet to rate a spot: stars, optional review, submit button.
///
/// Pre-filled with the user's existing review, which is then updated.
class RateSpotSheet extends ConsumerStatefulWidget {
  const RateSpotSheet({required this.spotId, super.key});

  final String spotId;

  static Future<void> show(BuildContext context, String spotId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // Above the shell: its '+' button would cover the sheet.
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => RateSpotSheet(spotId: spotId),
    );
  }

  @override
  ConsumerState<RateSpotSheet> createState() => _RateSpotSheetState();
}

class _RateSpotSheetState extends ConsumerState<RateSpotSheet> {
  // Form fields of the sheet only: no business state here (it lives in
  // RateController). ValueNotifier avoids a setState on the whole sheet.
  final _stars = ValueNotifier<int>(0);
  final _comment = TextEditingController();

  /// Once the user has touched the form, a late pre-fill must not erase it.
  bool _edited = false;

  @override
  void initState() {
    super.initState();
    _prefill(ref.read(myReviewProvider(widget.spotId)).value);
  }

  @override
  void dispose() {
    _stars.dispose();
    _comment.dispose();
    super.dispose();
  }

  void _prefill(Review? review) {
    if (review == null || _edited) return;
    _stars.value = review.value;
    _comment.text = review.comment ?? '';
  }

  void _onEdited() {
    _edited = true;
    ref.read(rateControllerProvider(widget.spotId).notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final provider = rateControllerProvider(widget.spotId);
    final state = ref.watch(provider);
    final loading = state is SubmitLoading;
    final l10n = context.l10n;
    // The existing review may arrive after the sheet is opened.
    ref.listen(myReviewProvider(widget.spotId), (_, next) {
      _prefill(next.value);
    });
    ref.listen(provider, (_, next) {
      if (next is SubmitSuccess) Navigator.of(context).pop();
    });

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.ratingTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<int>(
                valueListenable: _stars,
                builder: (context, stars, _) => StarPicker(
                  value: stars,
                  onChanged: loading
                      ? null
                      : (value) {
                          _stars.value = value;
                          _onEdited();
                        },
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _comment,
                enabled: !loading,
                minLines: 2,
                maxLines: 4,
                maxLength: RateSpot.maxCommentLength,
                decoration: InputDecoration(
                  labelText: l10n.ratingYourReview,
                  errorText: state is SubmitFailure
                      ? state.failure.toMessage(context)
                      : null,
                ),
                onChanged: (_) => _onEdited(),
              ),
              const SizedBox(height: 8),
              _SubmitButton(
                stars: _stars,
                loading: loading,
                onSubmit: (stars) => ref
                    .read(provider.notifier)
                    .submit(value: stars, comment: _comment.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Disabled until a star is selected, and while saving.
class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.stars,
    required this.loading,
    required this.onSubmit,
  });

  final ValueListenable<int> stars;
  final bool loading;
  final ValueChanged<int> onSubmit;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: stars,
      builder: (context, value, _) => FilledButton(
        onPressed: value > 0 && !loading ? () => onSubmit(value) : null,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: loading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.ratingSubmit),
        ),
      ),
    );
  }
}
