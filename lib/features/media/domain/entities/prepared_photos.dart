// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/media/domain/entities/local_photo.dart';

/// Photos of a spot, ready to be uploaded: compressed, plus the thumbnail
/// shown in the feed and on the map (built from the first photo).
class PreparedPhotos {
  const PreparedPhotos({required this.photos, required this.thumbnail});

  final List<LocalPhoto> photos;
  final LocalPhoto thumbnail;
}
