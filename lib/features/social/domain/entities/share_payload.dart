/// What is sent to the system share sheet. Pure Dart.
class SharePayload {
  const SharePayload({
    required this.text,
    required this.subject,
    required this.uri,
  });

  /// Message, link included.
  final String text;

  /// Used by apps with a title, such as emails.
  final String subject;
  final Uri uri;
}

/// Position of the button on screen. On iPad the share sheet is a popover
/// anchored to it, and the system refuses to open without it.
typedef ShareOrigin = ({double left, double top, double width, double height});
