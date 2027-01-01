import { assertFails, assertSucceeds, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { alice, bob, createEnv, firestoreOf, seed, validComment, validLike, validRating, validSpot } from './fixtures';

let env: RulesTestEnvironment;
beforeAll(async () => {
  env = await createEnv();
});
afterAll(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, 'spots/s1', validSpot(bob));
});

const at = (uid: string | undefined, path: string) => doc(firestoreOf(env, uid), path);

describe('likes/{uid}', () => {
  const mine = `spots/s1/likes/${alice}`;

  it('lets a user like and unlike', async () => {
    await assertSucceeds(setDoc(at(alice, mine), validLike()));
    await assertSucceeds(deleteDoc(at(alice, mine)));
  });

  it('rejects a like in the name of another user', async () => {
    await assertFails(setDoc(at(bob, mine), validLike()));
  });

  it('rejects removing the like of another user', async () => {
    await seed(env, mine, validLike());
    await assertFails(deleteDoc(at(bob, mine)));
  });

  it('rejects updating a like', async () => {
    await seed(env, mine, validLike());
    await assertFails(updateDoc(at(alice, mine), { createdAt: Timestamp.fromMillis(0) }));
  });

  it('rejects a like on a missing spot', async () => {
    await assertFails(setDoc(at(alice, `spots/ghost/likes/${alice}`), validLike()));
  });
});

describe('comments/{commentId}', () => {
  const path = 'spots/s1/comments/c1';

  it('lets the author publish 1 to 500 characters', async () => {
    await assertSucceeds(setDoc(at(alice, path), { ...validComment(), text: 'a' }));
    await assertSucceeds(setDoc(at(alice, 'spots/s1/comments/c2'), { ...validComment(), text: 'a'.repeat(500) }));
  });

  it('rejects an empty or too long text', async () => {
    await assertFails(setDoc(at(alice, path), { ...validComment(), text: '' }));
    await assertFails(setDoc(at(alice, path), { ...validComment(), text: 'a'.repeat(501) }));
  });

  it('rejects a comment in the name of another user', async () => {
    await assertFails(setDoc(at(bob, path), validComment(alice)));
  });

  it('rejects editing a comment', async () => {
    await seed(env, path, validComment());
    await assertFails(updateDoc(at(alice, path), { text: 'Edited' }));
  });

  it('lets only the author delete a comment', async () => {
    await seed(env, path, validComment());
    await assertFails(deleteDoc(at(bob, path)));
    await assertSucceeds(deleteDoc(at(alice, path)));
  });

  it('is closed to visitors', async () => {
    await assertFails(getDoc(at(undefined, path)));
  });
});

describe('ratings/{uid}', () => {
  const mine = `spots/s1/ratings/${alice}`;
  const rate = (value: unknown) => setDoc(at(alice, mine), { ...validRating(), value });

  it('accepts a rating from 1 to 5, then its change', async () => {
    await assertSucceeds(rate(1));
    await assertSucceeds(rate(5));
  });

  it.each([0, 6, 3.5, '4'])('rejects the value %s', async (value) => {
    await assertFails(rate(value));
  });

  it('rejects a rating in the name of another user', async () => {
    await assertFails(setDoc(at(bob, mine), validRating()));
  });

  it('rejects a review text over 500 characters', async () => {
    await assertFails(setDoc(at(alice, mine), { ...validRating(), comment: 'a'.repeat(501) }));
  });
});
