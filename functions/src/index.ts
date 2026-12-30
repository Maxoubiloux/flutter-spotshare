import { initializeApp } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';

// Admin SDK: uses the default service account (or the emulators locally).
initializeApp();

// Every function is deployed close to Firestore (europe-west1) and capped
// to keep costs bounded during the project.
setGlobalOptions({ region: 'europe-west1', maxInstances: 10 });

// Business functions (geocoding proxy, aggregates...) are exported here by
// the following tickets.
export { geocode, reverseGeocode } from './geo';
export { onCommentCreated, onCommentDeleted, onLikeWritten, onRatingWritten } from './aggregates';
export { onSpotWritten } from './spots';
