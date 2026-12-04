import 'package:material_ui/material_ui.dart';
import 'package:spotshare/l10n/app_localizations.dart';

extension L10nX on BuildContext {
  /// Strings of the current locale: `Text(context.l10n.commonRetry)`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
