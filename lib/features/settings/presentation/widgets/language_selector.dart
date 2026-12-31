import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/settings/presentation/controllers/locale_controller.dart';

/// Device language / French / English choice.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  /// Stands for "device language": a radio value cannot be `null` here,
  /// `null` means that nothing is selected.
  static const _system = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RadioGroup<String>(
      groupValue: ref.watch(localeControllerProvider)?.languageCode ?? _system,
      onChanged: (value) => ref
          .read(localeControllerProvider.notifier)
          .set(value == _system ? null : value),
      child: Column(
        children: [
          RadioListTile(
            value: _system,
            title: Text(l10n.settingsLanguageSystem),
          ),
          RadioListTile(value: 'fr', title: Text(l10n.settingsLanguageFr)),
          RadioListTile(value: 'en', title: Text(l10n.settingsLanguageEn)),
        ],
      ),
    );
  }
}
