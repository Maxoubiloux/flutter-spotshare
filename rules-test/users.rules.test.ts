import { assertFails, assertSucceeds, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, setDoc, updateDoc, writeBatch } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { alice, bob, createEnv, firestoreOf, seed, validFavorite, validLike, validSpot, validUser } from './fixtures';

let env: RulesTestEnvironment;
beforeAll(async () => {
  env = await createEnv();
});
afterAll(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const user = (uid?: string, of = alice) => doc(firestoreOf(env, uid), `users/${of}`);

describe('users/{uid}', () => {
  it('lets a signed-in user read any profile', async () => {
    await seed(env, `users/${alice}`, validUser());
    await assertSucceeds(getDoc(user(bob)));
  });

  it('rejects an anonymous read', async () => {
    await assertFails(getDoc(user()));
  });

  it('lets a user create their own profile', async () => {
    await assertSucceeds(setDoc(user(alice), validUser()));
  });

  it('rejects writing the profile of someone else', async () => {
    await assertFails(setDoc(user(bob), validUser()));
    await seed(env, `users/${alice}`, validUser());
    await assertFails(updateDoc(user(bob), { bio: 'Hacked' }));
  });

  it('lets a user update their own profile', async () => {
    await seed(env, `users/${alice}`, validUser());
    await assertSucceeds(updateDoc(user(alice), { bio: 'New', locale: 'en', themeMode: 'dark' }));
    await assertSucceeds(updateDoc(user(alice), { locale: null }));
  });

  it('rejects a client write of spotsCount', async () => {
    await assertFails(setDoc(user(alice), { ...validUser(), spotsCount: 99 }));
    await seed(env, `users/${alice}`, validUser());
    await assertFails(updateDoc(user(alice), { spotsCount: 99 }));
  });

  it('rejects a bio over 280 characters', async () => {
    await assertFails(setDoc(user(alice), { ...validUser(), bio: 'a'.repeat(281) }));
    await seed(env, `users/${alice}`, validUser());
    await assertFails(updateDoc(user(alice), { bio: 'a'.repeat(281) }));
    await assertSucceeds(updateDoc(user(alice), { bio: 'a'.repeat(280) }));
  });

  it('rejects an unknown theme or language', async () => {
    await seed(env, `users/${alice}`, validUser());
    await assertFails(updateDoc(user(alice), { themeMode: 'pink' }));
    await assertFails(updateDoc(user(alice), { locale: 'de' }));
  });

  it('rejects deleting a profile', async () => {
    await seed(env, `users/${alice}`, validUser());
    await assertFails(deleteDoc(user(alice)));
  });
});

describe('users/{uid}/favorites', () => {
  const path = `users/${alice}/favorites/s1`;
  beforeEach(() => seed(env, 'spots/s1', validSpot(bob)));

  /** The app writes the like and the favourite together. */
  function likeAndFavorite(uid: string) {
    const db = firestoreOf(env, uid);
    return writeBatch(db)
      .set(doc(db, `spots/s1/likes/${alice}`), validLike())
      .set(doc(db, path), validFavorite())
      .commit();
  }

  it('lets a user add, read and remove their own favourite', async () => {
    await assertSucceeds(likeAndFavorite(alice));
    const favorite = doc(firestoreOf(env, alice), path);
    await assertSucceeds(getDoc(favorite));
    await assertSucceeds(deleteDoc(favorite));
  });

  it('rejects a favourite without the matching like', async () => {
    await assertFails(setDoc(doc(firestoreOf(env, alice), path), validFavorite()));
  });

  it('rejects any access by another user', async () => {
    await assertFails(likeAndFavorite(bob));
    await seed(env, path, validFavorite());
    const favorite = doc(firestoreOf(env, bob), path);
    await assertFails(getDoc(favorite));
    await assertFails(deleteDoc(favorite));
  });
});

describe('any other collection', () => {
  it('is closed by default', async () => {
    const other = doc(firestoreOf(env, alice), 'secrets/x');
    await assertFails(getDoc(other));
    await assertFails(setDoc(other, { a: 1 }));
  });
});
