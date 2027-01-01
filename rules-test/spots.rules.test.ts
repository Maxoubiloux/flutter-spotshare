import { assertFails, assertSucceeds, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { alice, bob, createEnv, firestoreOf, seed, validSpot } from './fixtures';

let env: RulesTestEnvironment;
beforeAll(async () => {
  env = await createEnv();
});
afterAll(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const spot = (uid?: string) => doc(firestoreOf(env, uid), 'spots/s1');
const create = (changes: object) => setDoc(spot(alice), { ...validSpot(), ...changes });

describe('read', () => {
  beforeEach(() => seed(env, 'spots/s1', validSpot()));

  it('is open to signed-in users', async () => {
    await assertSucceeds(getDoc(spot(bob)));
  });

  it('is closed to visitors', async () => {
    await assertFails(getDoc(spot()));
  });
});

describe('create', () => {
  it('accepts a valid spot with counters at zero', async () => {
    await assertSucceeds(create({}));
  });

  it('rejects a spot whose authorId is another user', async () => {
    await assertFails(create({ authorId: bob }));
  });

  it.each(['likesCount', 'commentsCount', 'ratingCount', 'ratingAvg'])(
    'rejects a spot created with %s above zero',
    async (counter) => {
      await assertFails(create({ [counter]: 5 }));
    },
  );

  it('rejects a title under 3 or over 80 characters', async () => {
    await assertFails(create({ title: 'ab' }));
    await assertFails(create({ title: 'a'.repeat(81) }));
  });

  it('rejects a spot without photo or with 7 photos', async () => {
    await assertFails(create({ photoUrls: [] }));
    await assertFails(create({ photoUrls: Array(7).fill('https://example.com/0.jpg') }));
  });

  it('rejects an unknown category', async () => {
    await assertFails(create({ category: 'casino' }));
  });

  it('rejects an unknown field', async () => {
    await assertFails(create({ isSponsored: true }));
  });

  it('rejects more than 10 tags', async () => {
    await assertFails(create({ tags: Array(11).fill('tag') }));
  });

  it('rejects a creation date chosen by the client', async () => {
    await assertFails(create({ createdAt: new Date(2030, 0, 1) }));
  });

  // A wrong type would crash the app of every user who loads the feed.
  it.each(['authorName', 'thumbUrl', 'videoUrl', 'updatedAt'])(
    'rejects a wrong type for %s',
    async (field) => {
      await assertFails(create({ [field]: { not: 'expected' } }));
    },
  );
});

describe('update', () => {
  beforeEach(() => seed(env, 'spots/s1', validSpot()));

  it('lets the author change the title', async () => {
    await assertSucceeds(updateDoc(spot(alice), { title: 'Nouveau titre', updatedAt: serverTimestamp() }));
  });

  it('rejects a change by another user', async () => {
    await assertFails(updateDoc(spot(bob), { title: 'Nouveau titre' }));
  });

  it.each(['likesCount', 'commentsCount', 'ratingCount', 'ratingAvg'])(
    'rejects a client update of %s, even by the author',
    async (counter) => {
      await assertFails(updateDoc(spot(alice), { [counter]: 100 }));
    },
  );

  it('rejects a change of author', async () => {
    await assertFails(updateDoc(spot(alice), { authorId: bob }));
  });

  it('applies the same limits as creation', async () => {
    await assertFails(updateDoc(spot(alice), { title: 'ab' }));
    await assertFails(updateDoc(spot(alice), { photoUrls: [] }));
  });
});

describe('delete', () => {
  beforeEach(() => seed(env, 'spots/s1', validSpot()));

  it('is allowed to the author', async () => {
    await assertSucceeds(deleteDoc(spot(alice)));
  });

  it('is refused to another user', async () => {
    await assertFails(deleteDoc(spot(bob)));
  });
});
