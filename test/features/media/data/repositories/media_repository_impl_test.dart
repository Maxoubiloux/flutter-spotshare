import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/data/datasources/image_codec_data_source.dart';
import 'package:spotshare/features/media/data/datasources/image_picker_data_source.dart';
import 'package:spotshare/features/media/data/datasources/local_files_data_source.dart';
import 'package:spotshare/features/media/data/repositories/media_repository_impl.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:uuid/uuid.dart';

class _MockPicker extends Mock implements ImagePickerDataSource {}

void main() {
  late Directory root;
  late Directory documents;
  late _MockPicker picker;
  late MediaRepositoryImpl repository;

  /// Writes a [width] x [height] JPEG in the picker's "temp" folder.
  String tempPhoto(int width, int height) {
    final path = p.join(root.path, 'tmp', 'picked.jpg');
    Directory(p.dirname(path)).createSync(recursive: true);
    final image = img.Image(width: width, height: height);
    File(path).writeAsBytesSync(img.encodeJpg(image));
    return path;
  }

  setUpAll(() => registerFallbackValue(ImageSource.camera));

  setUp(() {
    root = Directory.systemTemp.createTempSync('media_test');
    documents = Directory(p.join(root.path, 'documents'))..createSync();
    picker = _MockPicker();
    repository = MediaRepositoryImpl(
      picker: picker,
      files: LocalFilesDataSource(documentsDirectory: () async => documents),
      codec: const ImageCodecDataSource(),
      uuid: const Uuid(),
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('copies picked file into pending_photos', () async {
    final temp = tempPhoto(40, 30);
    when(() => picker.pickImage(any())).thenAnswer((_) async => XFile(temp));

    final result = await repository.pick(PhotoSource.camera);

    final photo = (result as Success<LocalPhoto?>).value!;
    expect(p.dirname(photo.path), p.join(documents.path, 'pending_photos'));
    expect(File(photo.path).existsSync(), isTrue);
    expect((photo.width, photo.height), (40, 30));
  });

  test('returns null when the picker is cancelled', () async {
    when(() => picker.pickImage(any())).thenAnswer((_) async => null);

    final result = await repository.pick(PhotoSource.gallery);

    expect((result as Success<LocalPhoto?>).value, isNull);
  });

  test('maps a refused camera to PermissionFailure', () async {
    when(() => picker.pickImage(any()))
        .thenThrow(PlatformException(code: 'camera_access_denied'));

    final result = await repository.pick(PhotoSource.camera);

    final failure = (result as Err).failure;
    expect(failure, isA<PermissionFailure>());
    expect(failure.message, 'camera-denied');
  });

  test('recovers a photo lost while Android killed the app', () async {
    final temp = tempPhoto(20, 20);
    when(picker.retrieveLostData)
        .thenAnswer((_) async => LostDataResponse(file: XFile(temp)));

    final result = await repository.retrieveLostPhoto();

    expect((result as Success<LocalPhoto?>).value, isNotNull);
  });

  test('compresses then builds a thumbnail next to the photo', () async {
    final temp = tempPhoto(2400, 1800);
    when(() => picker.pickImage(any())).thenAnswer((_) async => XFile(temp));
    final picked =
        (await repository.pick(PhotoSource.camera) as Success).value
            as LocalPhoto;

    final compressed =
        (await repository.compress(picked) as Success<LocalPhoto>).value;
    final thumb =
        (await repository.thumbnail(compressed) as Success<LocalPhoto>).value;

    expect((compressed.width, compressed.height), (1600, 1200));
    expect(compressed.path, picked.path);
    expect(p.basename(thumb.path), endsWith('_thumb.jpg'));
    expect(thumb.width, 400);
  });

  test('finds a photo again after the app folder has moved', () async {
    when(() => picker.pickImage(any()))
        .thenAnswer((_) async => XFile(tempPhoto(800, 600)));
    final photo =
        (await repository.pick(PhotoSource.camera) as Success).value
            as LocalPhoto;
    final stale = p.join(
      root.path,
      'previous',
      'pending_photos',
      p.basename(photo.path),
    );

    final compressed = await repository.compress(photo.copyWith(path: stale));

    expect((compressed as Success<LocalPhoto>).value.path, photo.path);
  });

  test('deleteLocal also removes the thumbnail', () async {
    when(() => picker.pickImage(any()))
        .thenAnswer((_) async => XFile(tempPhoto(800, 600)));
    final photo =
        (await repository.pick(PhotoSource.camera) as Success).value
            as LocalPhoto;
    final thumb =
        (await repository.thumbnail(photo) as Success<LocalPhoto>).value;

    await repository.deleteLocal(photo.path);

    expect(File(photo.path).existsSync(), isFalse);
    expect(File(thumb.path).existsSync(), isFalse);
  });

  test('does not keep the copy of a file that is not an image', () async {
    final path = p.join(root.path, 'notes.txt');
    File(path).writeAsStringSync('hello');
    when(() => picker.pickImage(any())).thenAnswer((_) async => XFile(path));

    final result = await repository.pick(PhotoSource.gallery);

    expect(result, isA<Err<LocalPhoto?>>());
    final pending = Directory(p.join(documents.path, 'pending_photos'));
    expect(pending.listSync(), isEmpty);
  });
}
