import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/annotation/presentation/annotation_exporter.dart';
import 'package:spotshare/features/media/data/datasources/local_files_data_source.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:uuid/uuid.dart';

class _MockMediaRepository extends Mock implements MediaRepository {}

void main() {
  late Directory documents;
  late _MockMediaRepository media;
  late AnnotationExporter exporter;
  final boundaryKey = GlobalKey();

  setUpAll(
    () =>
        registerFallbackValue(const LocalPhoto(path: '', width: 0, height: 0)),
  );

  setUp(() {
    documents = Directory.systemTemp.createTempSync('annotation_test');
    media = _MockMediaRepository();
    when(() => media.deleteLocal(any())).thenAnswer((_) async {});
    exporter = AnnotationExporter(
      media: media,
      files: LocalFilesDataSource(documentsDirectory: () async => documents),
      uuid: const Uuid(),
    );
  });

  tearDown(() => documents.deleteSync(recursive: true));

  /// A 100 x 50 boundary, like a photo displayed small on screen.
  Future<void> pumpBoundary(WidgetTester tester) => tester.pumpWidget(
    Center(
      child: RepaintBoundary(
        key: boundaryKey,
        child: const SizedBox(
          width: 100,
          height: 50,
          child: ColoredBox(color: Colors.red),
        ),
      ),
    ),
  );

  testWidgets('exports at the image resolution, not the screen one', (
    tester,
  ) async {
    when(() => media.compress(any())).thenAnswer(
      (i) async => Success(i.positionalArguments.first as LocalPhoto),
    );
    await pumpBoundary(tester);

    final result = await tester.runAsync(
      () => exporter.export(boundaryKey: boundaryKey, imageWidth: 400),
    );

    final photo = unwrap(result!);
    expect((photo.width, photo.height), (400, 200));
    expect(photo.path, contains('pending_photos'));
    final png = img.decodePng(File(photo.path).readAsBytesSync());
    expect(png?.width, 400);
  });

  testWidgets('deletes the file when compression fails', (tester) async {
    when(() => media.compress(any()))
        .thenAnswer((_) async => const Err(UnknownFailure('media')));
    await pumpBoundary(tester);

    final result = await tester.runAsync(
      () => exporter.export(boundaryKey: boundaryKey, imageWidth: 400),
    );

    expect(result, isA<Err<LocalPhoto>>());
    verify(() => media.deleteLocal(any())).called(1);
  });
}
