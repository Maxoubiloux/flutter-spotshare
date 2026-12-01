# Cloud Functions (TypeScript, 2nd gen)

`functions/package.json` : scripts `build` (tsc), `lint` (eslint), `test` (vitest/jest + emulator), `serve` (`npm run build && firebase emulators:start --only functions`). Node 20 ou 22, région `europe-west1`.

## src/index.ts
```ts
import { initializeApp } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';
initializeApp();
setGlobalOptions({ region: 'europe-west1', maxInstances: 10 });

export { geocode, reverseGeocode, placesAutocomplete } from './geo';
export { onRatingWritten, onLikeWritten, onCommentCreated } from './aggregates';
```

## src/geo.ts : proxy avec secret
```ts
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';

const MAPS_API_KEY = defineSecret('MAPS_API_KEY');

export const geocode = onCall(
  { secrets: [MAPS_API_KEY], enforceAppCheck: true },
  async (req) => {
    if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in required');
    const address = String(req.data?.address ?? '').trim();
    if (address.length < 3 || address.length > 200) {
      throw new HttpsError('invalid-argument', 'address');
    }
    const url = new URL('https://maps.googleapis.com/maps/api/geocode/json');
    url.searchParams.set('address', address);
    url.searchParams.set('key', MAPS_API_KEY.value());
    url.searchParams.set('language', req.data?.lang === 'en' ? 'en' : 'fr');
    const res = await fetch(url);
    if (!res.ok) throw new HttpsError('unavailable', 'geocoding');
    const body = await res.json();
    return (body.results ?? []).slice(0, 5).map((r: any) => ({
      address: r.formatted_address,
      lat: r.geometry.location.lat,
      lng: r.geometry.location.lng,
    }));
  },
);
```

## src/aggregates.ts : compteurs en transaction
```ts
import { onDocumentWritten } from 'firebase-functions/v2/firestore';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

export const onLikeWritten = onDocumentWritten('spots/{spotId}/likes/{uid}', async (event) => {
  const before = event.data?.before.exists;
  const after = event.data?.after.exists;
  const delta = !before && after ? 1 : before && !after ? -1 : 0;
  if (delta === 0) return;
  await getFirestore().doc(`spots/${event.params.spotId}`)
    .update({ likesCount: FieldValue.increment(delta) });
});

export const onRatingWritten = onDocumentWritten('spots/{spotId}/ratings/{uid}', async (event) => {
  const db = getFirestore();
  const spotRef = db.doc(`spots/${event.params.spotId}`);
  const oldV = event.data?.before.data()?.value as number | undefined;
  const newV = event.data?.after.data()?.value as number | undefined;
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(spotRef);
    if (!snap.exists) return;
    let { ratingAvg = 0, ratingCount = 0 } = snap.data()!;
    let sum = ratingAvg * ratingCount;
    if (oldV !== undefined) { sum -= oldV; ratingCount -= 1; }
    if (newV !== undefined) { sum += newV; ratingCount += 1; }
    tx.update(spotRef, { ratingCount, ratingAvg: ratingCount ? sum / ratingCount : 0 });
  });
});
```

## Commandes
```bash
npm --prefix functions run build
npm --prefix functions run lint
firebase functions:secrets:set MAPS_API_KEY      # demandé interactivement, jamais en clair dans le dépôt
firebase emulators:start --only functions,firestore,auth
firebase deploy --only functions                 # après accord explicite
```
Pour l'émulateur, le secret local se place dans `functions/.secret.local` (`MAPS_API_KEY=...`), fichier gitignoré.
