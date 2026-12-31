import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, GeoPoint, serverTimestamp, setDoc, Timestamp } from 'firebase/firestore';

export const alice = 'alice';
export const bob = 'bob';

/** `demo-` projects never reach real Firebase resources. */
export function createEnv(): Promise<RulesTestEnvironment> {
  // Emulator addresses come from the variables set by `emulators:exec`.
  return initializeTestEnvironment({
    projectId: 'demo-spotshare',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
    storage: { rules: readFileSync('../storage.rules', 'utf8') },
  });
}

/** Firestore of a signed-in user, or of a visitor without `uid`. */
export function firestoreOf(env: RulesTestEnvironment, uid?: string) {
  const context = uid ? env.authenticatedContext(uid) : env.unauthenticatedContext();
  return context.firestore();
}

/** Writes a document without the rules, to prepare a test. */
export function seed(env: RulesTestEnvironment, path: string, data: object): Promise<void> {
  return env.withSecurityRulesDisabled((context) => setDoc(doc(context.firestore(), path), data));
}

// The documents below are the ones the app writes.

export const validUser = () => ({
  displayName: 'Alice',
  bio: 'Street art',
  avatarUrl: null,
  locale: null,
  themeMode: 'system',
  createdAt: serverTimestamp(),
});

export const validSpot = (authorId = alice) => ({
  authorId,
  authorName: 'Alice',
  title: 'Café Kitsuné',
  description: 'Un bon café.',
  category: 'cafe',
  tags: ['coffee'],
  address: '2 Place de Valois, Paris',
  geo: { geohash: 'u09tvw0', geopoint: new GeoPoint(48.86, 2.33) },
  photoUrls: ['https://example.com/0.jpg'],
  thumbUrl: 'https://example.com/thumb.jpg',
  videoUrl: null,
  ratingAvg: 0,
  ratingCount: 0,
  likesCount: 0,
  commentsCount: 0,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
});

export const validComment = (authorId = alice) => ({
  authorId,
  authorName: 'Alice',
  authorAvatar: null,
  text: 'Très joli !',
  createdAt: Timestamp.now(),
});

export const validRating = () => ({
  value: 4,
  comment: null,
  userName: 'Alice',
  userAvatar: null,
  createdAt: Timestamp.now(),
});

export const validLike = () => ({ createdAt: Timestamp.now() });

export const validFavorite = (spotId = 's1') => ({
  spotId,
  title: 'Café Kitsuné',
  thumbUrl: null,
  createdAt: Timestamp.now(),
});
