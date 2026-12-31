import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/utils/app_version.dart';
import 'package:spotshare/features/settings/presentation/widgets/language_selector.dart';
import 'package:spotshare/features/settings/presentation/widgets/theme_selector.dart';

/// Theme, language and app version. Each selector watches its own state.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            // Keeps the content readable on a tablet.
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: EdgeInsets.all(context.spacing.md),
              children: [
                _SectionTitle(l10n.settingsTheme),
                const ThemeSelector(),
                _SectionTitle(l10n.settingsLanguage),
                const LanguageSelector(),
                _SectionTitle(l10n.settingsAbout),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.appTitle),
                  subtitle: const Text(appVersion),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: context.spacing.md),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
