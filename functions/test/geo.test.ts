// Run with `npm test` (Node's built-in test runner, TypeScript stripped).
import assert from 'node:assert/strict';
import { describe, it } from 'node:test';

import { geocodeHandler, reverseGeocodeHandler } from '../src/geo.ts';

const signedIn = { auth: { uid: 'u1' } };

/** A fake `fetch` answering [results], recording the requested URLs. */
function fakeFetch(results: unknown[], ok = true, status = 'OK') {
  const urls: URL[] = [];
  const fetchFn = (async (input: URL) => {
    urls.push(input);
    return { ok, json: async () => ({ status, results }) };
  }) as unknown as typeof fetch;
  return { fetchFn, urls };
}

function place(n: number) {
  return {
    formatted_address: `${n} Rue de Rivoli, Paris`,
    geometry: { location: { lat: 48.85 + n / 1000, lng: 2.35 } },
  };
}

/** Asserts that [promise] rejects with an HttpsError of [code]. */
async function rejectsWith(promise: Promise<unknown>, code: string) {
  await assert.rejects(promise, (e: { code?: string }) => e.code === code);
}

describe('geocode', () => {
  it('rejects unauthenticated calls', async () => {
    const { fetchFn, urls } = fakeFetch([]);
    await rejectsWith(
      geocodeHandler({ data: { address: 'Paris' } }, 'key', fetchFn),
      'unauthenticated',
    );
    assert.equal(urls.length, 0);
  });

  it('rejects too short address', async () => {
    const { fetchFn } = fakeFetch([]);
    await rejectsWith(
      geocodeHandler({ ...signedIn, data: { address: ' ab ' } }, 'key', fetchFn),
      'invalid-argument',
    );
  });

  it('returns at most 5 results', async () => {
    const { fetchFn, urls } = fakeFetch([1, 2, 3, 4, 5, 6, 7].map(place));
    const results = await geocodeHandler(
      { ...signedIn, data: { address: 'Rue de Rivoli', lang: 'en' } },
      'secret-key',
      fetchFn,
    );
    assert.equal(results.length, 5);
    assert.deepEqual(results[0], {
      address: '1 Rue de Rivoli, Paris',
      lat: 48.851,
      lng: 2.35,
    });
    assert.equal(urls[0].searchParams.get('key'), 'secret-key');
    assert.equal(urls[0].searchParams.get('language'), 'en');
  });

  it('maps an HTTP error to unavailable', async () => {
    const { fetchFn } = fakeFetch([], false);
    await rejectsWith(
      geocodeHandler({ ...signedIn, data: { address: 'Paris' } }, 'k', fetchFn),
      'unavailable',
    );
  });
});

describe('input and API errors', () => {
  it('rejects a non-string address', async () => {
    const { fetchFn, urls } = fakeFetch([]);
    await rejectsWith(
      geocodeHandler({ ...signedIn, data: { address: { a: 1 } } }, 'k', fetchFn),
      'invalid-argument',
    );
    assert.equal(urls.length, 0);
  });

  it('rejects null coordinates instead of reading them as 0', async () => {
    const { fetchFn, urls } = fakeFetch([]);
    await rejectsWith(
      reverseGeocodeHandler({ ...signedIn, data: { lat: null, lng: null } }, 'k', fetchFn),
      'invalid-argument',
    );
    assert.equal(urls.length, 0);
  });

  it('reports a refused key as unavailable, not as no result', async () => {
    const { fetchFn } = fakeFetch([], true, 'REQUEST_DENIED');
    await rejectsWith(
      geocodeHandler({ ...signedIn, data: { address: 'Paris' } }, 'k', fetchFn),
      'unavailable',
    );
  });

  it('treats ZERO_RESULTS as an empty answer', async () => {
    const { fetchFn } = fakeFetch([], true, 'ZERO_RESULTS');
    const results = await geocodeHandler(
      { ...signedIn, data: { address: 'Nowhere' } },
      'k',
      fetchFn,
    );
    assert.deepEqual(results, []);
  });
});

describe('reverseGeocode', () => {
  it('rejects out of range coordinates', async () => {
    const { fetchFn } = fakeFetch([]);
    await rejectsWith(
      reverseGeocodeHandler({ ...signedIn, data: { lat: 91, lng: 0 } }, 'k', fetchFn),
      'invalid-argument',
    );
  });

  it('returns the first formatted address', async () => {
    const { fetchFn, urls } = fakeFetch([place(1), place(2)]);
    const address = await reverseGeocodeHandler(
      { ...signedIn, data: { lat: 48.85, lng: 2.35 } },
      'k',
      fetchFn,
    );
    assert.equal(address, '1 Rue de Rivoli, Paris');
    assert.equal(urls[0].searchParams.get('latlng'), '48.85,2.35');
  });

  it('answers not-found when nothing matches', async () => {
    const { fetchFn } = fakeFetch([], true, 'ZERO_RESULTS');
    await rejectsWith(
      reverseGeocodeHandler({ ...signedIn, data: { lat: 0, lng: 0 } }, 'k', fetchFn),
      'not-found',
    );
  });
});
