# F32 — Annotation de photo au doigt

> **Enablers** : F31 · **Débloque** : F33 · **Branche** : `feature/f32-photo-annotation`
> **Skills à lire** : `media-annotation` (§Éditeur d'annotation, §Export), `riverpod-state`, `ui-guidelines` (§7), `testing`

## 1. Objectif & exigences du sujet
Permettre de dessiner directement sur une photo avant publication (couleurs, épaisseur, annuler / rétablir / effacer), puis exporter l'image annotée en pleine résolution.
Exigences couvertes : §2.4 « possibilité d'annoter les photos en dessinant directement dessus » ; §3.4 fluidité (repaint isolé, pas d'allocation par frame).

## 2. Contrats
**Consommés** : `LocalPhoto`, `MediaRepository.compress` (F31), `uuidProvider` (F01).

**Fournis** (`lib/features/annotation/`) :
```dart
// domain/entities/stroke.dart (Dart pur : pas d'Offset ni de Color Flutter dans le domain)
@freezed
abstract class StrokePoint with _$StrokePoint { const factory StrokePoint(double x, double y) = _StrokePoint; } // normalisé 0..1
@freezed
abstract class Stroke with _$Stroke {
  const factory Stroke({required List<StrokePoint> points, required int colorValue, required double width}) = _Stroke;
}

// domain/entities/annotation_state.dart
@freezed
abstract class AnnotationState with _$AnnotationState {
  const factory AnnotationState({
    @Default(<Stroke>[]) List<Stroke> strokes,
    @Default(<Stroke>[]) List<Stroke> redoStack,
    Stroke? current,                       // trait en cours
    @Default(0xFFE53935) int colorValue,
    @Default(6) double width,
  }) = _AnnotationState;
}

// domain/annotation_reducer.dart — logique pure et testable
abstract final class AnnotationReducer {
  static AnnotationState start(AnnotationState s, StrokePoint p);
  static AnnotationState extend(AnnotationState s, StrokePoint p);
  static AnnotationState end(AnnotationState s);     // ajoute current à strokes, vide redoStack
  static AnnotationState undo(AnnotationState s);
  static AnnotationState redo(AnnotationState s);
  static AnnotationState clear(AnnotationState s);
}
```
- `AnnotationController extends Notifier<AnnotationState>` (`annotationControllerProvider`, autoDispose) : délègue à `AnnotationReducer` ; `setColor(int)`, `setWidth(double)`.
- `AnnotationPainter extends CustomPainter` : code du skill (`Paint` réutilisé, conversion normalisé → pixels, `shouldRepaint` sur `strokes`/`current`/`image`).
- `AnnotationExporter` (`presentation/annotation_exporter.dart`) : `RenderRepaintBoundary.toImage(pixelRatio: imageWidth / boundaryWidth)` → PNG → écrit dans `pending_photos/<uuid>.png` → `MediaRepository.compress` → `LocalPhoto` JPEG.
- **`AnnotationEditorPage({required String photoPath})`** : renvoie via `context.pop(LocalPhoto)` l'image annotée (ou `null` si annulé). Ouverte par F33 avec `Navigator.push`/`context.push<LocalPhoto>` (pas de route nommée).
- Widgets : `AnnotationCanvas` (`RepaintBoundary` + `AspectRatio` + `LayoutBuilder` + `GestureDetector onPan*` + `CustomPaint` ; image chargée en `ui.Image` avec `targetWidth: 1600`), `AnnotationToolbar` (palette 6 couleurs du `ColorScheme` + blanc/noir, `Slider` épaisseur 2–20, undo, redo, clear, valider), `ColorDot`.

## 3. Fichiers à créer
```
lib/features/annotation/domain/entities/{stroke,annotation_state}.dart
lib/features/annotation/domain/annotation_reducer.dart
lib/features/annotation/presentation/controllers/annotation_controller.dart
lib/features/annotation/presentation/annotation_painter.dart
lib/features/annotation/presentation/annotation_exporter.dart
lib/features/annotation/presentation/pages/annotation_editor_page.dart
lib/features/annotation/presentation/widgets/{annotation_canvas,annotation_toolbar,color_dot}.dart
test/features/annotation/domain/annotation_reducer_test.dart
test/features/annotation/presentation/annotation_painter_test.dart
test/features/annotation/presentation/widgets/annotation_canvas_test.dart
```

## 4. Backend
Aucun.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `annotationTitle` | Annoter la photo | Annotate photo |
| `annotationUndo` | Annuler | Undo |
| `annotationRedo` | Rétablir | Redo |
| `annotationClear` | Tout effacer | Clear all |
| `annotationWidth` | Épaisseur | Stroke width |
| `annotationColor` | Couleur {name} | {name} colour |
| `annotationDone` | Valider | Done |
| `annotationExporting` | Enregistrement de l'image… | Saving image… |

## 6. Étapes (1 commit chacune)
1. Entités + `AnnotationReducer` + tests → `feat(annotation): add stroke model and reducer`
2. `AnnotationController` + `AnnotationPainter` + tests → `feat(annotation): paint strokes with custom painter`
3. `AnnotationCanvas` + `AnnotationToolbar` + `AnnotationEditorPage` → `feat(annotation): add drawing editor`
4. `AnnotationExporter` (pleine résolution + compression) → `feat(annotation): export annotated photo`
5. Test widget du canvas → `test(annotation): cover drawing gestures`

## 7. Critères d'acceptation
- [ ] Le dessin suit le doigt sans latence visible (60 fps sur appareil physique).
- [ ] Les traits restent alignés si l'écran pivote (coordonnées normalisées).
- [ ] L'export a la résolution de la photo d'origine (max 1600 px), pas celle de l'écran.
- [ ] Aucun `Paint`/`Path` alloué en dehors de `paint()` à chaque frame inutilement ; `RepaintBoundary` présent.
- [ ] `domain/` n'importe pas Flutter (les couleurs sont des `int`).

## 8. Tests attendus
- `annotation_reducer_test.dart` : `'start extend end produces one stroke'`, `'undo moves last stroke to redo stack'`, `'redo restores it'`, `'new stroke clears redo stack'`, `'clear removes everything'`.
- `annotation_painter_test.dart` : `'shouldRepaint is true when strokes change'`, `'shouldRepaint is false for identical inputs'`.
- `annotation_canvas_test.dart` : `'dragging on the canvas adds a stroke'` (image factice 10×10 via `PictureRecorder`).

## 9. Questions de soutenance probables
- Pourquoi stocker des points normalisés entre 0 et 1 ?
- Comment l'export obtient-il la pleine résolution ?
- Pourquoi la logique d'annotation est-elle un reducer pur séparé du Notifier ?
