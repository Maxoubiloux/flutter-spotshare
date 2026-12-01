---
name: build-release
description: Construit et installe SpotShare pour démo ou rendu — run debug/profile sur appareil physique, APK/AAB Android signés, IPA iOS, variables via --dart-define-from-file, obfuscation, vérifications de taille et de perf. À utiliser via /build-release [android|ios|profile|install].
disable-model-invocation: true
argument-hint: "[android | ios | profile | install | size]"
---

# /build-release

## Pré-vol (toujours)
1. `/check` complet au vert.
2. `flutter devices` → identifier l'appareil physique.
3. `env/prod.json` présent (sinon le créer depuis `env/prod.example.json` ; **ne jamais l'afficher ni le committer**).

## Selon `$ARGUMENTS`

### `profile` : répétition de la démo, mesure des perfs
```bash
flutter run --profile -d <deviceId> --dart-define-from-file=env/prod.json
```
Ouvrir DevTools (lien affiché) → Performance : scroller le feed, ouvrir une fiche (Hero), manipuler la carte. Viser des barres UI et Raster sous 16 ms (sous 8 ms sur un écran 120 Hz). Exporter une capture de la timeline comme preuve si besoin.

### `android`
```bash
flutter build apk --release --split-per-abi --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols
```
- Signature : `android/key.properties` (gitignoré) + `upload-keystore.jks`. Créer la clé une fois avec `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`, puis la référencer dans `android/app/build.gradle.kts` (`signingConfigs.release`).
- Ajouter le **SHA-1 de la clé release** dans Firebase (Google Sign-In) et dans la restriction de la clé Maps.
- Sorties : `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`, `build/app/outputs/bundle/release/app-release.aab`.

### `ios` (macOS uniquement)
```bash
cd ios && pod install --repo-update && cd ..
flutter build ipa --release --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols
```
Signature : ouvrir `ios/Runner.xcworkspace` → Signing & Capabilities → Team. Pour une démo sur iPhone personnel, un compte Apple gratuit suffit avec `flutter run --release -d <iphone>` (profil valable 7 jours).

### `install`
```bash
flutter install -d <deviceId> --release          # installe le dernier build
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk   # alternative Android
```

### `size`
```bash
flutter build apk --release --analyze-size --target-platform android-arm64
```
Puis DevTools → App Size. Repérer les assets lourds et les packages inutiles.

## Checklist démo (3 min sur appareil physique)
- [ ] Build **release ou profile**, jamais debug (le debug est lent et affiche une bannière)
- [ ] Compte de démo connecté, données seed riches (photos réelles, plusieurs catégories et villes)
- [ ] Localisation et caméra autorisées à l'avance ; mode avion testé (scénario offline)
- [ ] Thème sombre et changement de langue prêts à montrer
- [ ] Batterie et luminosité OK, notifications coupées ; plan B : vidéo de la démo plus un APK sur un 2e appareil
