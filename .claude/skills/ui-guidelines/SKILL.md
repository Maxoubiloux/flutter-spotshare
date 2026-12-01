---
name: ui-guidelines
description: Règles UI de SpotShare — découpage des widgets (build ≤ 80 lignes), const, Material 3 clair/sombre, responsive téléphone/tablette, feed vertical, Hero et AnimatedSwitcher, CachedNetworkImage, performance 60/120 fps, localisation FR/EN persistée, accessibilité. À utiliser pour créer ou relire tout widget, page, thème ou chaîne affichée.
---

# UI & widgets

## 1. Découpage de l'arbre (noté)
- **`build()` ≤ 80 lignes, sans exception.** Vérifié par `dart run .claude/scripts/check_build_length.dart lib`.
- Extraire en **classes `StatelessWidget`**, pas en méthodes `Widget _buildHeader()`. Une classe peut être `const` et a son propre `Element`, donc elle n'est pas reconstruite si ses paramètres ne changent pas.
- Préférer `StatelessWidget` / `ConsumerWidget`. `StatefulWidget` uniquement pour posséder un contrôleur (`PageController`, `TextEditingController`, `AnimationController`, `GlobalKey<FormState>`), toujours avec un `dispose()`.
- Un widget = un fichier dans `presentation/widgets/`, sauf petits widgets privés très liés.

## 2. `const` systématique
- Constructeurs `const` sur tous les widgets sans état mutable (`const SpotCard({super.key, required this.spot})`).
- `const` sur `SizedBox`, `EdgeInsets`, `Icon`, `Text('...')` statiques, `Duration`, listes littérales.
- Les lints `prefer_const_constructors`, `prefer_const_constructors_in_immutables`, `prefer_const_declarations` et `prefer_const_literals_to_create_immutables` sont activés en erreur dans `analysis_options.yaml`. `dart fix --apply` en corrige la plupart.
- Espacements via des constantes (`AppSpacing.md`) ou des widgets `const Gap(16)` maison.

## 3. Thème Material 3
```dart
abstract final class AppTheme {
  static const _seed = Color(0xFF2E7D6B);
  static ThemeData light() => _base(ColorScheme.fromSeed(seedColor: _seed));
  static ThemeData dark() => _base(ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark));
  static ThemeData _base(ColorScheme scheme) => ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        textTheme: Typography.material2021().black, // adapter
        cardTheme: const CardThemeData(clipBehavior: Clip.antiAlias),
        extensions: const [AppSpacing.regular],
      );
}
```
- **Jamais de couleur en dur** dans un widget : `Theme.of(context).colorScheme.primary`, `textTheme.titleLarge`.
- `ThemeMode` géré par un `ThemeController extends Notifier<ThemeMode>`, persisté dans `shared_preferences` et branché sur `MaterialApp.router(themeMode: ...)`.
- Tester **chaque écran en clair ET en sombre** : des captures des deux sont exigées dans le README.
- `SafeArea` sur toutes les pages (sauf le feed plein écran, qui gère lui-même les insets via `MediaQuery.paddingOf`).

## 4. Responsive
Breakpoints : compact < 600, medium 600–840, expanded > 840 (Material 3 window size classes).
```dart
class ResponsiveScaffold extends StatelessWidget {
  // compact  : NavigationBar en bas
  // medium+  : NavigationRail à gauche ; détail affiché à côté de la liste (master-detail) sur expanded
}
```
- `LayoutBuilder` pour les décisions locales (nombre de colonnes de la grille « mes spots » : `(width / 180).floor().clamp(2, 6)`), `MediaQuery.sizeOf(context)` (pas `MediaQuery.of`, qui rebuild à chaque changement d'inset) pour le global, `OrientationBuilder` pour la galerie.
- Pas de tailles en dur dépendant de l'écran ; `Flexible`/`Expanded`, `AspectRatio`, `FractionallySizedBox`.
- Vérifier sur un petit téléphone (360×640), un grand et une tablette, en portrait et en paysage.

## 5. Feed vertical immersif
- `PageView.builder(scrollDirection: Axis.vertical, controller: _pageController)`, une `FeedCard` plein écran par spot.
- Pagination : charger la page suivante quand `index >= items.length - 3`.
- Pré-charger l'image suivante (`precacheImage`) dans `onPageChanged`.
- Actions superposées (like, note, commentaire, partage) : chaque bouton est son propre `ConsumerWidget`, pour qu'un like ne rebuild pas la carte.
- Vidéos courtes (optionnel) : `video_player`, initialiser seulement la page courante ±1 et `dispose` les autres.

## 6. Animations
- **Hero** entre `FeedCard`/marqueur de carte/tuile du dashboard et la fiche : `Hero(tag: 'spot-${spot.id}-photo-0', child: CachedNetworkImage(...))`. Le tag doit être **unique à l'écran** : si le même spot apparaît deux fois, ajouter la source (`'feed-'`, `'grid-'`).
- **AnimatedSwitcher** pour basculer loading/data/error et pour l'icône favori (avec `ValueKey(isLiked)`, transition `ScaleTransition`).
- Micro-interactions : `AnimatedScale` au tap du like, plus `HapticFeedback.lightImpact()`.
- Durées entre 150 et 300 ms ; courbes `Curves.easeOutCubic` / `Easing.emphasizedDecelerate`.

## 7. Images & performance (60/120 fps, zéro jank)
- `CachedNetworkImage(imageUrl:, memCacheWidth: (width * dpr).round(), fit: BoxFit.cover, placeholder: shimmer, errorWidget:)` : **toujours dimensionner** le décodage.
- Listes : `ListView.builder` / `GridView.builder` / `SliverList`, jamais `ListView(children: [...])` sur des données.
- `RepaintBoundary` autour des éléments animés indépendants (carte de feed, canvas d'annotation).
- Ne pas animer `Opacity` (préférer `FadeTransition` / `AnimatedOpacity`) ; éviter `saveLayer` (ombres et clips coûteux en liste).
- Calculs lourds (compression d'image, tri d'un gros jeu de données) via `Isolate.run`, hors du thread UI.
- Profiler en **mode profile sur appareil physique** : `flutter run --profile`, DevTools → Performance (barres UI/Raster < 16 ms, < 8 ms à 120 Hz).

## 8. Localisation FR / EN (persistée)
`l10n.yaml` :
```yaml
arb-dir: lib/l10n
template-arb-file: app_fr.arb
output-localization-file: app_localizations.dart
nullable-getter: false
```
> Depuis Flutter 3.32+, le code l10n est généré dans le dossier source (`synthetic-package` supprimé). Importer `package:spotshare/l10n/app_localizations.dart`.

- `pubspec.yaml` : `flutter: generate: true` ; dépendances `flutter_localizations: {sdk: flutter}` et `intl`.
- Extension : `extension L10nX on BuildContext { AppLocalizations get l10n => AppLocalizations.of(this); }`
- `MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, locale: ref.watch(localeControllerProvider))`
- `LocaleController extends Notifier<Locale?>` : `null` = langue du système ; le choix est persisté dans `shared_preferences` (clé `locale`) et synchronisé dans `users/{uid}.locale`.
- **Aucune chaîne en dur** dans un `Text` : `Text(context.l10n.feedEmpty)`. Pluriels et placeholders ICU : `"likesCount": "{count, plural, =0{Aucun j'aime} =1{1 j'aime} other{{count} j'aime}}"`.
- Ajouter **chaque clé dans les deux ARB** dans le même commit, puis `flutter gen-l10n`.
- Dates et nombres : `DateFormat.yMMMd(locale)`, `NumberFormat.decimalPattern(locale)`.
- Ne pas oublier `CFBundleLocalizations` (fr, en) dans `ios/Runner/Info.plist`.

## 9. Accessibilité
- Cibles tactiles ≥ 48×48 dp ; `tooltip` sur les `IconButton` ; `Semantics(label:)` sur les images de spot (titre).
- Contraste : se fier aux rôles du `ColorScheme` (`onPrimary` sur `primary`...).
- Supporter `MediaQuery.textScalerOf` jusqu'à 1.5 sans overflow (`Flexible`, `maxLines` + `overflow: TextOverflow.ellipsis`).

## 10. Formulaires
- `Form` + `GlobalKey<FormState>` dans un `State` ; `TextFormField` avec `autovalidateMode: AutovalidateMode.onUserInteraction` (validation en temps réel).
- Les validateurs réutilisent les **value objects du domain** (même règle côté UI et côté métier) et retournent un message l10n.
- `TextEditingController` créés dans `initState` et libérés dans `dispose`.
- Bouton « Publier » désactivé tant que le formulaire est invalide ou que l'état est `SubmitLoading` (afficher un spinner dans le bouton).
- `inputFormatters` (`LengthLimitingTextInputFormatter`), `textInputAction` + `onFieldSubmitted` pour enchaîner les champs.
