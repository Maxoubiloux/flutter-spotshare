---
name: defense-prep
description: Prépare la soutenance SpotShare (3 min de démo live sur appareil physique + 12 min de questions avec modification de code en direct) — script de démo, fiche « pourquoi ce choix », questions probables avec réponses ancrées dans le code réel, exercices de modification live. À utiliser via /defense-prep [membre|axe].
disable-model-invocation: true
argument-hint: "[nom du membre ou axe fonctionnel]"
---

# /defense-prep

Toutes les réponses s'appuient sur **le code réel du dépôt**, avec des liens `fichier:ligne`. Pas de réponse générique. Produire un fichier `docs/defense/<membre-ou-global>.md`, non noté mais utile à l'équipe.

## 1. Script de démo (3 min chronométrées)
Proposer un enchaînement ≈ 20-25 s par étape, montrant un maximum de critères notés :
1. Connexion Google (session persistée : relancer l'app, on reste connecté).
2. Feed vertical : swipe fluide, like (micro-animation + haptique), note, commentaire inline.
3. Tap → **Hero** vers la fiche → carrousel → plein écran zoom.
4. Carte : clusters, zoom, filtre 5 km, tap marqueur → aperçu.
5. Création : photo caméra → **annotation au doigt** → GPS + adresse auto → validation temps réel → publier.
6. **Mode avion** : créer un spot → badge « en attente » → réactiver le réseau → synchronisation automatique.
7. Réglages : bascule **sombre** et **FR → EN** (persistés), puis passage sur tablette ou en rotation si disponible.
8. Partage natif (share sheet) d'un spot avec deep link.

## 2. Fiche « pourquoi » (à justifier oralement en 30 s chacune)
Pour chaque choix, donner le problème, le choix, l'alternative écartée et l'endroit dans le code :
- Riverpod plutôt que BLoC ; Notifier écrit à la main plutôt que codegen.
- Clean Architecture : ce que gagne le domain pur (tests, changement de backend).
- Drift comme source de vérité plutôt que le seul cache Firestore ; l'outbox ; l'idempotence par uuid client.
- Compteurs dans les Cloud Functions plutôt que le client (rules + intégrité) ; transaction.
- Géocodage par Function + `defineSecret` ; la clé Maps SDK restreinte reste côté client.
- `const`, découpage en `StatelessWidget`, `select`, `RepaintBoundary`, `memCacheWidth`.
- `AsyncValue` / sealed + switch exhaustif : le compilateur garantit que tous les états sont gérés.

## 3. Questions probables (préparer une réponse et le fichier à ouvrir)
- « Montrez-moi qu'un like ne reconstruit pas toute la page. » → DevTools rebuild tracker + `LikeButton` `ConsumerWidget`.
- « Que se passe-t-il si la synchro échoue à moitié ? » → ordre des ops, retry, idempotence.
- « Comment empêchez-vous un utilisateur de modifier le spot d'un autre ? » → rules + test de rules.
- « Où est la clé d'API cartographique ? » → `local.properties` / xcconfig restreint + secret de Function.
- « Pourquoi ce widget est un StatefulWidget ? » → il possède un contrôleur (dispose).
- « Comment testez-vous un Notifier ? » → `ProviderContainer.test` + overrides.
- « Différence entre `ref.watch` et `ref.read` ? », « `autoDispose` ? », « `const` : quel gain ? », « Hero : comment est choisi le tag ? »
- « Comment est persistée la langue ? » → `LocaleController` + `shared_preferences`.
- « Dart 3 : où utilisez-vous sealed / records / patterns ? »

## 4. Modifications live à répéter (chaque membre sur son axe)
Exercices de moins de 3 min, à faire **sans IA** pour être prêt :
- Ajouter un champ (ex. `priceRange`) : entité → DTO → mapper → table Drift → formulaire → fiche → ARB.
- Ajouter une catégorie de spot (enum + l10n + icône + rules).
- Changer la couleur seed du thème, ou la durée et la courbe d'une animation.
- Ajouter une règle de validation (titre sans emoji) dans le value object, et son test.
- Changer le rayon par défaut du filtre de proximité.
- Ajouter une clé de traduction et l'utiliser.

## 5. Répartition
Si `$ARGUMENTS` désigne un membre ou un axe, générer la fiche ciblée sur ses fichiers (`git log --author`), pour que **chacun maîtrise son code** et ait lu celui des autres sur les points transverses (architecture, état, sync).
