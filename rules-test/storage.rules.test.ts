import { assertFails, assertSucceeds, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { getBytes, ref, uploadBytes } from 'firebase/storage';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { alice, bob, createEnv } from './fixtures';

let env: RulesTestEnvironment;
beforeAll(async () => {
  env = await createEnv();
});
afterAll(() => env.cleanup());
beforeEach(() => env.clearStorage());

const MB = 1024 * 1024;

function upload(uid: string, path: string, { size = 100, contentType = 'image/jpeg' } = {}) {
  const storage = env.authenticatedContext(uid).storage();
  return uploadBytes(ref(storage, path), new Uint8Array(size), { contentType });
}

describe('spots/{uid}/{spotId}', () => {
  const path = `spots/${alice}/s1/0.jpg`;

  it('accepts an image under 5 MB from the owner', async () => {
    await assertSucceeds(upload(alice, path, { size: 5 * MB - 1 }));
  });

  it('rejects a file that is not an image', async () => {
    await assertFails(upload(alice, path, { contentType: 'application/pdf' }));
  });

  it('rejects an image of 5 MB or more', async () => {
    await assertFails(upload(alice, path, { size: 5 * MB }));
  });

  it('rejects a write in the folder of another user', async () => {
    await assertFails(upload(bob, path));
  });

  it('is readable by signed-in users only', async () => {
    await upload(alice, path);
    await assertSucceeds(getBytes(ref(env.authenticatedContext(bob).storage(), path)));
    await assertFails(getBytes(ref(env.unauthenticatedContext().storage(), path)));
  });
});

describe('avatars/{uid}', () => {
  const path = `avatars/${alice}/avatar.jpg`;

  it('accepts an image under 2 MB from the owner', async () => {
    await assertSucceeds(upload(alice, path, { size: 2 * MB - 1 }));
  });

  it('rejects an image of 2 MB or more', async () => {
    await assertFails(upload(alice, path, { size: 2 * MB }));
  });

  it('rejects the avatar of another user', async () => {
    await assertFails(upload(bob, path));
  });
});

describe('any other path', () => {
  it('is closed by default', async () => {
    await assertFails(upload(alice, 'other/file.jpg'));
  });
});
