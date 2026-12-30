import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/location_picker_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';

/// Where the spot is: GPS position or address search.
class LocationSection extends ConsumerWidget {
  const LocationSection({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(
      spotEditorControllerProvider(spotId).select((d) => d.address),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.spacing.sm,
      children: [
        Text(
          context.l10n.editorLocation,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (address.isNotEmpty)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place),
            title: Text(address),
          ),
        OutlinedButton.icon(
          key: const Key('spotEditor.myPosition'),
          onPressed: () => _useMyPosition(context, ref),
          icon: const Icon(Icons.my_location),
          label: Text(context.l10n.editorUseMyPosition),
        ),
        _AddressSearch(spotId: spotId),
      ],
    );
  }

  Future<void> _useMyPosition(BuildContext context, WidgetRef ref) async {
    final editor = ref.read(spotEditorControllerProvider(spotId).notifier);
    final lang = Localizations.localeOf(context).languageCode;
    final result = await ref
        .read(locationPickerControllerProvider.notifier)
        .useCurrentPosition(lang: lang);
    if (!context.mounted) return;
    switch (result) {
      case Success(:final value):
        editor.setLocation(
          lat: value.lat,
          lng: value.lng,
          address: value.label,
        );
      case Err(:final failure):
        context.showError(failure.toMessage(context));
    }
  }
}

/// Search field and its suggestions.
class _AddressSearch extends ConsumerWidget {
  const _AddressSearch({required this.spotId});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions = ref.watch(locationPickerControllerProvider);
    final picker = ref.read(locationPickerControllerProvider.notifier);
    final lang = Localizations.localeOf(context).languageCode;

    void select(AddressSuggestion s) {
      ref
          .read(spotEditorControllerProvider(spotId).notifier)
          .setLocation(lat: s.lat, lng: s.lng, address: s.label);
      FocusScope.of(context).unfocus();
      picker.clear();
    }

    return Column(
      children: [
        TextField(
          key: const Key('spotEditor.address'),
          decoration: InputDecoration(
            labelText: context.l10n.editorSearchAddress,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (query) => picker.search(query, lang: lang),
        ),
        switch (suggestions) {
          AsyncData(:final value) => Column(
            children: [
              for (final s in value)
                ListTile(title: Text(s.label), onTap: () => select(s)),
            ],
          ),
          AsyncError(:final error) => Text(
            error is Failure
                ? error.toMessage(context)
                : context.l10n.errorUnknown,
          ),
          AsyncLoading() => const LinearProgressIndicator(),
        },
      ],
    );
  }
}
