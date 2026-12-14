import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Round picture of a user, or the first letter of [name] when there is
/// no picture (or it fails to load).
///
/// Reused by the comments (F15) and ratings (F16).
class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.name, this.url, this.radius = 20, super.key});

  final String? url;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final initial = _Initial(name: name, radius: radius);
    if (url == null || url.isEmpty) {
      return CircleAvatar(radius: radius, child: initial);
    }
    final diameter = radius * 2;
    return CircleAvatar(
      radius: radius,
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: url,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          // Decoded at its displayed size, not at the file's 512 px.
          memCacheWidth: (diameter * MediaQuery.devicePixelRatioOf(context))
              .round(),
          placeholder: (_, _) => initial,
          errorWidget: (_, _, _) => initial,
        ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name, required this.radius});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    // `characters` handles letters made of several code units (emoji, é...).
    final letter = trimmed.isEmpty
        ? '?'
        : trimmed.characters.first.toUpperCase();
    return Text(letter, style: TextStyle(fontSize: radius * 0.8));
  }
}
