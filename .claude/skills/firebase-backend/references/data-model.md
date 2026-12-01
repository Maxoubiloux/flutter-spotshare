# Modèle Firestore SpotShare

```
users/{uid}
  displayName: string (2..40)
  bio: string (<= 280)
  avatarUrl: string?
  locale: 'fr' | 'en'
  themeMode: 'system' | 'light' | 'dark'
  createdAt: timestamp
  spotsCount: int                  # écrit par Function
  └── favorites/{spotId}           # accès rapide « mes favoris »
        spotId, title, thumbUrl, createdAt   # dénormalisé pour le dashboard

spots/{spotId}                     # spotId = uuid v4 généré côté client
  authorId: string (uid)
  authorName: string               # dénormalisé
  title: string (3..80)
  description: string (<= 2000)
  category: 'cafe'|'viewpoint'|'streetArt'|'restaurant'|'park'|'other'
  tags: string[] (<= 10)
  address: string
  geo: { geohash: string, geopoint: GeoPoint }   # format geoflutterfire_plus
  photoUrls: string[] (1..6)       # Storage spots/{uid}/{spotId}/{n}.jpg
  thumbUrl: string                 # miniature pour feed/carte
  ratingAvg: number                # Function
  ratingCount: int                 # Function
  likesCount: int                  # Function
  commentsCount: int               # Function
  createdAt, updatedAt: timestamp
  ├── ratings/{uid}                # 1 note par utilisateur
  │     value: int (1..5), comment: string?, createdAt
  ├── likes/{uid}                  # existence = liké
  │     createdAt
  └── comments/{commentId}
        authorId, authorName, authorAvatar, text (1..500), createdAt
```

## Index composites (`firestore.indexes.json`)
- `spots` : `category ASC, createdAt DESC` (filtre par catégorie dans le feed)
- `spots` : `authorId ASC, createdAt DESC` (dashboard « mes spots »)
- `comments` : `createdAt DESC` (index simple, automatique)

## Diagramme de classes (à reprendre dans le README)
```mermaid
classDiagram
  class AppUser { uid; displayName; bio; avatarUrl; locale; themeMode }
  class Spot { id; authorId; title; description; category; tags; address; lat; lng; photoUrls; ratingAvg; ratingCount; likesCount; createdAt }
  class Rating { userId; value; comment; createdAt }
  class Comment { id; authorId; text; createdAt }
  class Favorite { spotId; title; thumbUrl }
  class PendingOp { id; type; payload; attempts; createdAt }
  AppUser "1" --> "*" Spot : crée
  AppUser "1" --> "*" Favorite : possède
  Spot "1" --> "*" Rating
  Spot "1" --> "*" Comment
  PendingOp ..> Spot : synchronise
```
