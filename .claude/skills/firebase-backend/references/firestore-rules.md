# Règles de sécurité de référence

## firestore.rules
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function signedIn() { return request.auth != null; }
    function isSelf(uid) { return signedIn() && request.auth.uid == uid; }
    function unchanged(field) {
      return !(field in request.resource.data) || request.resource.data[field] == resource.data[field];
    }
    function validString(v, min, max) { return v is string && v.size() >= min && v.size() <= max; }

    match /users/{uid} {
      allow read: if signedIn();
      allow create: if isSelf(uid)
        && request.resource.data.keys().hasOnly(['displayName','bio','avatarUrl','locale','themeMode','createdAt'])
        && validString(request.resource.data.displayName, 2, 40);
      allow update: if isSelf(uid)
        && request.resource.data.diff(resource.data).affectedKeys()
             .hasOnly(['displayName','bio','avatarUrl','locale','themeMode'])
        && (!('bio' in request.resource.data) || validString(request.resource.data.bio, 0, 280));
      allow delete: if false;

      match /favorites/{spotId} {
        allow read, write: if isSelf(uid);
      }
    }

    match /spots/{spotId} {
      allow read: if signedIn();
      allow create: if signedIn()
        && request.resource.data.authorId == request.auth.uid
        && request.resource.data.keys().hasOnly(['authorId','authorName','title','description','category',
             'tags','address','geo','photoUrls','thumbUrl','ratingAvg','ratingCount','likesCount',
             'commentsCount','createdAt','updatedAt'])
        && validString(request.resource.data.title, 3, 80)
        && validString(request.resource.data.description, 0, 2000)
        && request.resource.data.category in ['cafe','viewpoint','streetArt','restaurant','park','other']
        && request.resource.data.tags is list && request.resource.data.tags.size() <= 10
        && request.resource.data.photoUrls is list
        && request.resource.data.photoUrls.size() >= 1 && request.resource.data.photoUrls.size() <= 6
        // compteurs initialisés à 0 uniquement
        && request.resource.data.ratingCount == 0 && request.resource.data.likesCount == 0
        && request.resource.data.commentsCount == 0;
      allow update: if signedIn() && resource.data.authorId == request.auth.uid
        && unchanged('authorId') && unchanged('ratingAvg') && unchanged('ratingCount')
        && unchanged('likesCount') && unchanged('commentsCount') && unchanged('createdAt')
        && validString(request.resource.data.title, 3, 80);
      allow delete: if signedIn() && resource.data.authorId == request.auth.uid;

      match /ratings/{uid} {
        allow read: if signedIn();
        allow create, update: if isSelf(uid)
          && request.resource.data.value is int
          && request.resource.data.value >= 1 && request.resource.data.value <= 5;
        allow delete: if isSelf(uid);
      }
      match /likes/{uid} {
        allow read: if signedIn();
        allow create, delete: if isSelf(uid);
        allow update: if false;
      }
      match /comments/{commentId} {
        allow read: if signedIn();
        allow create: if signedIn() && request.resource.data.authorId == request.auth.uid
          && validString(request.resource.data.text, 1, 500);
        allow update: if false;
        allow delete: if signedIn() && resource.data.authorId == request.auth.uid;
      }
    }

    match /{document=**} { allow read, write: if false; }
  }
}
```

## storage.rules
```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    function isImage() { return request.resource.contentType.matches('image/.*'); }
    function under(mb) { return request.resource.size < mb * 1024 * 1024; }

    match /spots/{uid}/{spotId}/{file} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == uid && isImage() && under(5);
      allow delete: if request.auth != null && request.auth.uid == uid;
    }
    match /avatars/{uid}/{file} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == uid && isImage() && under(2);
    }
    match /{all=**} { allow read, write: if false; }
  }
}
```

## Déploiement (après accord explicite)
```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```
