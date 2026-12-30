import 'package:material_ui/material_ui.dart';

/// Yes / no question. `false` when dismissed.
Future<bool> confirm(BuildContext context, String question) async {
  final labels = MaterialLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(labels.cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(labels.okButtonLabel),
        ),
      ],
    ),
  );
  return answer ?? false;
}
