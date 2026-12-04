import { logger } from 'firebase-functions';
import { defineSecret } from 'firebase-functions/params';
import { HttpsError, onCall } from 'firebase-functions/v2/https';

// Geocoding proxy: the Google Maps key lives only here, as a Secret Manager
// secret (`firebase functions:secrets:set MAPS_API_KEY`). It is never in the
// repository nor in the app: the client calls these functions instead.
const MAPS_API_KEY = defineSecret('MAPS_API_KEY');

const GEOCODE_URL = 'https://maps.googleapis.com/maps/api/geocode/json';
const MAX_RESULTS = 5;

/** What the app receives for an address search. */
export interface AddressResult {
  address: string;
  lat: number;
  lng: number;
}

/** The parts of a callable request the handlers use (easy to fake in tests). */
export interface GeoRequest {
  auth?: unknown;
  data?: unknown;
}

type Fetch = typeof fetch;

interface GeocodeResponse {
  status?: string;
  results?: {
    formatted_address: string;
    geometry: { location: { lat: number; lng: number } };
  }[];
}

/** Every geocoding call must come from a signed-in user. */
function requireAuth(req: GeoRequest): void {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in required');
}

/** Only the two languages of the app; anything else falls back to French. */
function language(data: Record<string, unknown>): 'fr' | 'en' {
  return data.lang === 'en' ? 'en' : 'fr';
}

/** Calls the Google Geocoding API and returns its parsed body. */
async function callGeocoding(
  params: Record<string, string>,
  apiKey: string,
  fetchFn: Fetch,
): Promise<GeocodeResponse> {
  const url = new URL(GEOCODE_URL);
  for (const [key, value] of Object.entries(params)) {
    url.searchParams.set(key, value);
  }
  url.searchParams.set('key', apiKey);
  const res = await fetchFn(url);
  if (!res.ok) throw new HttpsError('unavailable', 'geocoding');
  const body = (await res.json()) as GeocodeResponse;
  // Google answers HTTP 200 even for a refused key or an exhausted quota:
  // only `OK` and `ZERO_RESULTS` are real answers. The rest is logged (the
  // key itself is never logged) and reported as unavailable.
  if (body.status !== 'OK' && body.status !== 'ZERO_RESULTS') {
    logger.error('Geocoding API error', { status: body.status });
    throw new HttpsError('unavailable', 'geocoding');
  }
  return body;
}

/** Address text -> at most 5 candidate positions. */
export async function geocodeHandler(
  req: GeoRequest,
  apiKey: string,
  fetchFn: Fetch = fetch,
): Promise<AddressResult[]> {
  requireAuth(req);
  const data = (req.data ?? {}) as Record<string, unknown>;
  // Strict typing: `String({})` would give "[object Object]".
  const address = typeof data.address === 'string' ? data.address.trim() : '';
  if (address.length < 3 || address.length > 200) {
    throw new HttpsError('invalid-argument', 'address');
  }
  const body = await callGeocoding(
    { address, language: language(data) },
    apiKey,
    fetchFn,
  );
  return (body.results ?? []).slice(0, MAX_RESULTS).map((r) => ({
    address: r.formatted_address,
    lat: r.geometry.location.lat,
    lng: r.geometry.location.lng,
  }));
}

/** Position -> readable address of the best match. */
export async function reverseGeocodeHandler(
  req: GeoRequest,
  apiKey: string,
  fetchFn: Fetch = fetch,
): Promise<string> {
  requireAuth(req);
  const data = (req.data ?? {}) as Record<string, unknown>;
  const { lat, lng } = data;
  // Numbers only: `Number(null)` would silently become 0 (a paid request
  // for the Gulf of Guinea).
  if (
    typeof lat !== 'number' || typeof lng !== 'number' ||
    !Number.isFinite(lat) || !Number.isFinite(lng) ||
    Math.abs(lat) > 90 || Math.abs(lng) > 180
  ) {
    throw new HttpsError('invalid-argument', 'position');
  }
  const body = await callGeocoding(
    { latlng: `${lat},${lng}`, language: language(data) },
    apiKey,
    fetchFn,
  );
  const first = body.results?.[0];
  if (!first) throw new HttpsError('not-found', 'address');
  return first.formatted_address;
}

// App Check: only our genuine app can call these functions, which protects
// the paid Google quota from scripts that would reuse the endpoint.
const options = { secrets: [MAPS_API_KEY], enforceAppCheck: true };

export const geocode = onCall(options, (req) =>
  geocodeHandler(req, MAPS_API_KEY.value()),
);

export const reverseGeocode = onCall(options, (req) =>
  reverseGeocodeHandler(req, MAPS_API_KEY.value()),
);
