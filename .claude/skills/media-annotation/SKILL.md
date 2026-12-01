---
name: media-annotation
description: Capture photo (caméra/galerie), prévisualisation, annotation par dessin au doigt sur la photo (CustomPainter), export PNG/JPEG compressé, galerie carrousel plein écran zoomable, upload Storage ou mise en attente offline. À utiliser pour tout ce qui touche à image_picker, permissions caméra, CustomPainter, carrousel ou upload d'images.
---

# Médias & annotation

## Capture
Package : `image_picker` (caméra + galerie, multi-sélection), plus `permission_handler` si un contrôle fin est nécessaire.
```dart
final picker = ImagePicker();
final XFile? shot = await picker.pickImage(
  source: ImageSource.camera,          // ou gallery
  maxWidth: 2048, imageQuality: 85,    // réduit la mémoire dès la capture
);
```
- **Android** : l'activité peut être tuée pendant la prise de vue. Appeler `picker.retrieveLostData()` au démarrage de l'éditeur.
- Permissions :
  - `ios/Runner/Info.plist` : `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription` (textes FR/EN) ;
  - `AndroidManifest.xml` : `CAMERA` uniquement si on utilise `camera`. `image_picker` passe par l'intent système, et le photo picker Android 13+ ne demande pas de permission stockage.
- Gérer le refus : message explicatif et bouton « Ouvrir les réglages » (`openAppSettings()`).
- Toujours tester sur **appareil physique** (l'émulateur iOS n'a pas de caméra).

## Éditeur d'annotation
Modèle immuable, rendu par `CustomPainter`, état dans un Notifier :
```dart
@immutable
class Stroke {
  const Stroke({required this.points, required this.color, required this.width});
  final List<Offset> points;   // coordonnées NORMALISÉES (0..1) => indépendantes de la taille d'affichage
  final Color color;
  final double width;
  Stroke append(Offset p) => Stroke(points: [...points, p], color: color, width: width);
}

class AnnotationState { final List<Stroke> strokes; final List<Stroke> redo; final Color color; final double width; ... }
class AnnotationController extends Notifier<AnnotationState> {
  void start(Offset n) / void extend(Offset n) / void end() / void undo() / void redo() / void clear()
}
```
Widget :
```dart
RepaintBoundary(                          // isole le repaint + sert à l'export
  key: _exportKey,
  child: AspectRatio(
    aspectRatio: image.width / image.height,
    child: LayoutBuilder(builder: (context, c) => GestureDetector(
      onPanStart: (d) => notifier.start(_norm(d.localPosition, c.biggest)),
      onPanUpdate: (d) => notifier.extend(_norm(d.localPosition, c.biggest)),
      onPanEnd: (_) => notifier.end(),
      child: CustomPaint(
        painter: AnnotationPainter(image: uiImage, strokes: strokes),
        size: c.biggest,
      ),
    )),
  ),
)
```
Painter :
```dart
class AnnotationPainter extends CustomPainter {
  AnnotationPainter({required this.image, required this.strokes});
  final ui.Image image;
  final List<Stroke> strokes;
  final Paint _paint = Paint()                       // réutilisé : pas d'allocation par frame
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    for (final s in strokes) {
      if (s.points.isEmpty) continue;
      final path = Path()..moveTo(s.points.first.dx * size.width, s.points.first.dy * size.height);
      for (final p in s.points.skip(1)) { path.lineTo(p.dx * size.width, p.dy * size.height); }
      canvas.drawPath(path, _paint..color = s.color..strokeWidth = s.width);
    }
  }

  @override
  bool shouldRepaint(AnnotationPainter old) => old.strokes != strokes || old.image != image;
}
```
- Charger l'image en `ui.Image` : `final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1600); (await codec.getNextFrame()).image`.
- Barre d'outils (widgets séparés) : couleurs, épaisseur (`Slider`), undo/redo/clear, valider.
- Ne pas mélanger `onPan*` et `onScale*` sur le même `GestureDetector`. Pour zoomer pendant l'annotation, désactiver le dessin et utiliser `InteractiveViewer`.

## Export
```dart
final boundary = _exportKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
final image = await boundary.toImage(pixelRatio: originalWidth / boundary.size.width); // pleine résolution
final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
final jpg = await Isolate.run(() => encodeJpg(bytes, quality: 85)); // package:image, hors thread UI
```
Écrire le résultat dans `getApplicationDocumentsDirectory()/pending_photos/...` (voir `offline-sync`), puis générer une miniature de 400 px pour `thumbUrl`.

## Upload
- `FirebaseStorage.instance.ref('spots/$uid/$spotId/$index.jpg').putFile(file, SettableMetadata(contentType: 'image/jpeg'))`.
- Suivre `snapshotEvents` pour une barre de progression ; `getDownloadURL()` en fin d'upload.
- Hors ligne : ne pas uploader ; ajouter une op `uploadPhoto` dans l'outbox.

## Galerie (fiche spot)
- Carrousel : `PageView.builder` + indicateur de points (widget `const` simple ou `smooth_page_indicator`).
- Plein écran : route modale avec `Hero` sur la même image, `InteractiveViewer(minScale: 1, maxScale: 4)` (ou `photo_view`), fermeture par swipe vers le bas.
- `CachedNetworkImage` avec `memCacheWidth` adapté ; haute résolution seulement en plein écran.

## Tests
- `AnnotationController` : start/extend/end produisent un `Stroke` ; undo/redo ; clear.
- `AnnotationPainter.shouldRepaint` : vrai si les strokes changent, faux sinon.
- Widget test : `tester.dragFrom(...)` sur le canvas → 1 stroke dans l'état (provider overridé, image factice 10×10 créée via `PictureRecorder`).
