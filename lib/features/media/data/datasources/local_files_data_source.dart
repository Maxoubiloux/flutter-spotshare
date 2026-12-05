import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The `pending_photos` folder in the app documents.
///
/// Documents (unlike the cache or temp folders) are never cleared by the
/// OS: a photo captured offline is still there after a restart, until the
/// sync uploads it (F34).
class LocalFilesDataSource {
  LocalFilesDataSource({Future<Directory> Function()? documentsDirectory})
    : _documentsDirectory =
          documentsDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _documentsDirectory;

  static const folderName = 'pending_photos';

  Future<Directory> _folder() async {
    final documents = await _documentsDirectory();
    return Directory(p.join(documents.path, folderName))
        .create(recursive: true);
  }

  /// Copies [sourcePath] into the folder as [fileName]; returns the new path.
  Future<String> persist(String sourcePath, String fileName) async {
    final folder = await _folder();
    final copy = await File(sourcePath).copy(p.join(folder.path, fileName));
    return copy.path;
  }

  /// Path of a sibling file, e.g. the thumbnail of a photo.
  String sibling(String path, String suffix) =>
      p.join(p.dirname(path), '${p.basenameWithoutExtension(path)}$suffix.jpg');

  Future<void> delete(String path) async {
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }
}
