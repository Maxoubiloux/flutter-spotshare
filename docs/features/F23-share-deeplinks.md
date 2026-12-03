# F23 — Partage et deep links

> **Enablers** : F21 · **Débloque** : — · **Branche** : `feature/f23-share-deeplinks`
> **Skills à lire** : `architecture`, `riverpod-state`, `bootstrap` (§8 Plateformes), `testing`

## 1. Objectif & exigences du sujet
Partager un spot vers d'autres applications via le share sheet natif, avec un lien qui rouvre directement la fiche du spot dans SpotShare.
Exigences couvertes : §2.5 « Partage externe : génération de Deep Links ou appel au Share Sheet natif ».

## 2. Contrats
**Consommés** : `Spot`, `spotProvider` (F05), `appRouterProvider`, `Routes.spot`, redirection `?from=` (F03/F10), `FeedActionsBar` et `SpotActionsBar` (emplacements `// F23: ShareButton`).

**Fournis** :
```dart
// lib/features/social/domain/entities/share_payload.dart (Dart pur)
class SharePayload { const SharePayload({required this.text, required this.uri}); final String text; final Uri uri; }

// lib/features/social/domain/usecases/build_share_payload.dart
class BuildSharePayload {
  const BuildSharePayload({required this.host});
  final String host;                                   // DEEP_LINK_HOST (dart-define)
  SharePayload call(Spot spot, {required String Function(Spot) message});
  // uri = https://<host>/spot/<id>
}

// lib/core/deeplink/deep_link_parser.dart (Dart pur)
/// Convertit https://<host>/spot/<id> ou spotshare://spot/<id> en chemin de route, sinon null.
String? parseDeepLink(Uri uri, {required String host});
```
- `ShareService` (`lib/features/social/data/share_service.dart`) : wrap de `share_plus` (`SharePlus.instance.share(ShareParams(text:, subject:))`) derrière l'interface `ShareGateway` du domain, pour être mocké.
- `ShareSpot` (use case) : construit le payload et appelle `ShareGateway.share`.
- **`ShareButton({required String spotId, ShareButtonStyle style})`** (`ConsumerWidget`) : lit le spot (`spotProvider`), appelle `ShareSpot`, `sharePositionOrigin` calculé depuis la `RenderBox` du bouton (obligatoire sur iPad). Ajouté dans `FeedActionsBar` (style overlay) et `SpotActionsBar` (style standard).
- `DeepLinkListener` (`lib/core/deeplink/deep_link_listener.dart`) : provider non autoDispose démarré dans `app.dart` ; avec `app_links`, lit `getInitialLink()` puis écoute `uriLinkStream`, applique `parseDeepLink` et appelle `router.go(path)`. Si l'utilisateur n'est pas connecté, la redirection F03 envoie vers `/login?from=/spot/<id>` puis revient sur la fiche.
- Désactiver la gestion de liens intégrée de Flutter pour éviter le double traitement : `flutter_deeplinking_enabled = false` (`AndroidManifest.xml` meta-data et `Info.plist` `FlutterDeepLinkingEnabled = NO`).

## 3. Fichiers à créer
```
lib/core/deeplink/deep_link_parser.dart
lib/core/deeplink/deep_link_listener.dart
lib/features/social/domain/entities/share_payload.dart
lib/features/social/domain/repositories/share_gateway.dart
lib/features/social/domain/usecases/{build_share_payload,share_spot}.dart
lib/features/social/data/share_service.dart
lib/features/social/presentation/widgets/share_button.dart
lib/features/social/presentation/social_providers.dart      (ajouter les providers)
lib/features/feed/presentation/widgets/feed_actions_bar.dart        (ajouter ShareButton)
lib/features/spot_detail/presentation/widgets/spot_actions_bar.dart (ajouter ShareButton)
test/core/deeplink/deep_link_parser_test.dart
test/features/social/domain/usecases/build_share_payload_test.dart
test/features/social/presentation/widgets/share_button_test.dart
```

Plateformes :
- Android `AndroidManifest.xml` : `intent-filter` `spotshare://spot` (schéma personnalisé, fonctionne sans vérification) **et** `intent-filter android:autoVerify="true"` pour `https://<DEEP_LINK_HOST>/spot`.
- iOS : `CFBundleURLTypes` avec le schéma `spotshare` ; Associated Domains `applinks:<DEEP_LINK_HOST>`.
- Hébergement des fichiers de vérification (`/.well-known/assetlinks.json`, `/.well-known/apple-app-site-association`) dans `hosting/` (Firebase Hosting) + page `hosting/spot/index.html` de repli (« Ouvrir dans l'app / Télécharger »). Le déploiement se fait seulement après accord de l'équipe.

## 4. Backend
Firebase Hosting (fichiers statiques de vérification). Aucune Function.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `shareAction` | Partager | Share |
| `shareMessage` | Découvre « {title} » sur SpotShare : {url} | Check out "{title}" on SpotShare: {url} |
| `shareSubject` | Un spot à découvrir | A spot to discover |

## 6. Étapes (1 commit chacune)
1. `parseDeepLink` + tests → `feat(deeplink): parse spot deep links`
2. `SharePayload`, `BuildSharePayload`, `ShareGateway`, `ShareSpot`, `ShareService` + tests → `feat(social): add share spot use case`
3. `ShareButton` dans le feed et la fiche + test → `feat(social): add native share button`
4. `DeepLinkListener` + config Android/iOS (schéma personnalisé) → `feat(deeplink): open spot detail from incoming links`
5. App Links / Universal Links + fichiers Hosting → `feat(deeplink): add verified https app links`

## 7. Critères d'acceptation
- [ ] Le share sheet natif s'ouvre sur Android et iOS (iPad compris, sans crash).
- [ ] `adb shell am start -a android.intent.action.VIEW -d "spotshare://spot/<id>"` ouvre la fiche, app fermée ou ouverte.
- [ ] Même scénario sur iOS : `xcrun simctl openurl booted spotshare://spot/<id>`.
- [ ] Lien reçu alors que l'utilisateur est déconnecté → connexion → fiche.

## 8. Tests attendus
- `deep_link_parser_test.dart` : `'parses https link'`, `'parses custom scheme link'`, `'returns null for unknown host'`, `'returns null for unsupported path'`.
- `build_share_payload_test.dart` : `'builds https uri with spot id'`.
- `share_button_test.dart` : `'tapping calls the share gateway with the spot link'`.

## 9. Questions de soutenance probables
- Quelle différence entre un schéma personnalisé et un App Link vérifié ?
- Que se passe-t-il si l'app est fermée quand le lien est ouvert ? (`getInitialLink`)
- Comment l'utilisateur non connecté revient-il sur la bonne fiche ?
