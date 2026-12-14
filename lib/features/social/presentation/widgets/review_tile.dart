import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';

/// One review of the community: author, stars, date and optional text.
class ReviewTile extends StatelessWidget {
  const ReviewTile({required this.review, super.key});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).format(review.createdAt.toLocal());
    final avatar = review.userAvatar;
    final name = review.userName.trim();
    final comment = review.comment;

    return ListTile(
      leading: CircleAvatar(
        child: avatar == null || avatar.isEmpty
            ? const Icon(Icons.person_outline)
            : ClipOval(
                child: SizedBox.square(
                  dimension: 40,
                  child: SpotImage(url: avatar, width: 40),
                ),
              ),
      ),
      title: Text(name.isEmpty ? context.l10n.commentsAnonymous : name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RatingStars(value: review.value.toDouble(), size: 16),
              const SizedBox(width: 8),
              Text(date),
            ],
          ),
          if (comment != null) Text(comment),
        ],
      ),
    );
  }
}
