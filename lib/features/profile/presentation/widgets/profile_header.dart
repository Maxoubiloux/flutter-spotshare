import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/app_async_view.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/features/profile/presentation/controllers/profile_bootstrapper.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/user_avatar.dart';

/// The fields shown by the header, and only them.
typedef _HeaderData = ({
  String name,
  String bio,
  String? avatarUrl,
  int spotsCount,
});

/// Avatar, name, bio and number of spots of the signed-in user.
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `select` keeps only the displayed fields: changing the language or
    // the theme (F12) updates the profile but does not rebuild the header.
    final header = ref.watch(
      myProfileProvider.select(
        (profile) => profile.whenData<_HeaderData?>(
          (p) => p == null
              ? null
              : (
                  name: p.displayName,
                  bio: p.bio,
                  avatarUrl: p.avatarUrl,
                  spotsCount: p.spotsCount,
                ),
        ),
      ),
    );
    return AppAsyncView<_HeaderData?>(
      value: header,
      onRetry: () => ref.invalidate(myProfileProvider),
      data: (data) => data == null
          // Document not created yet (e.g. first sign-in while offline):
          // rebuilding the bootstrapper calls ensureProfile again.
          ? AppErrorView(
              error: const NotFoundFailure(),
              onRetry: () => ref.invalidate(profileBootstrapperProvider),
            )
          : _HeaderContent(data: data),
    );
  }
}

class _HeaderContent extends StatelessWidget {
  const _HeaderContent({required this.data});

  final _HeaderData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing.sm,
        children: [
          UserAvatar(url: data.avatarUrl, name: data.name, radius: 48),
          Text(data.name, style: theme.textTheme.headlineSmall),
          if (data.bio.isNotEmpty)
            Text(
              data.bio,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          Text(
            context.l10n.profileSpotsCount(data.spotsCount),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
