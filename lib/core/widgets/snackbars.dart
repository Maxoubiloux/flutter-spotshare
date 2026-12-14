import 'package:material_ui/material_ui.dart';

/// Material 3 snackbars, shown from any widget under a [Scaffold].
extension SnackbarsX on BuildContext {
  /// Shows [message] with the error colours of the theme, with an
  /// optional [action] (e.g. "Open settings" after a refused permission).
  void showError(String message, {SnackBarAction? action}) {
    final colors = Theme.of(this).colorScheme;
    _show(
      SnackBar(
        backgroundColor: colors.errorContainer,
        content: Text(
          message,
          style: TextStyle(color: colors.onErrorContainer),
        ),
        action: action,
      ),
    );
  }

  /// Shows a neutral information [message].
  void showInfo(String message) => _show(SnackBar(content: Text(message)));

  void _show(SnackBar snackBar) {
    // Replace the current snackbar instead of queueing messages.
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}
