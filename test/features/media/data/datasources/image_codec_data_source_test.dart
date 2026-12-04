import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:spotshare/features/media/data/datasources/image_codec_data_source.dart';

void main() {
  late Directory dir;
  const codec = ImageCodecDataSource();

  String photo(int width, int height) {
    final path = p.join(dir.path, 'photo.jpg');
    File(
      path,
    ).writeAsBytesSync(img.encodeJpg(img.Image(width: width, height: height)));
    return path;
  }

  setUp(() => dir = Directory.systemTemp.createTempSync('codec_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('compress caps the width at 1600 px and keeps the ratio', () async {
    final path = photo(2000, 1000);

    final size = await codec.compress(path);

    expect(size, (1600, 800));
    final written = img.decodeJpg(File(path).readAsBytesSync())!;
    expect((written.width, written.height), (1600, 800));
  });

  test('compress does not enlarge a small photo', () async {
    expect(await codec.compress(photo(800, 600)), (800, 600));
  });

  test('thumbnail writes a 400 px wide copy next to the photo', () async {
    final source = photo(1600, 1200);
    final thumb = p.join(dir.path, 'photo_thumb.jpg');

    final size = await codec.thumbnail(source, thumb);

    expect(size, (400, 300));
    expect(File(thumb).existsSync(), isTrue);
    // The original is untouched.
    expect(await codec.size(source), (1600, 1200));
  });

  test('rejects a file that is not an image', () async {
    final path = p.join(dir.path, 'notes.txt');
    File(path).writeAsStringSync('hello');

    expect(codec.size(path), throwsA(isA<FormatException>()));
  });
}
