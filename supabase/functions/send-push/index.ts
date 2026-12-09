// Supabase Edge Function: send-push
//
// Deployed with: supabase functions deploy send-push --no-verify-jwt
//
// Why this exists: FCM can only be sent from a trusted server.
//
// Security model:
//  1. The caller sends its Firebase ID token in the Authorization header.
//  2. This function verifies that token against Google's public keys.
//  3. It reads the notification document from Firestore with the Admin SDK
//     service account and requires `fromUid == callerUid`, so a client can
//     only trigger a push for a notification it actually wrote.
//  4. Title/body come from Firestore, never from the request body.
//
// Required secrets (set with `supabase secrets set`):
//   FIREBASE_SERVICE_ACCOUNT_B64  base64 of the Firebase service account JSON
//   FIREBASE_PROJECT_ID           optional, defaults to foundly-mobile

import {
  SignJWT,
  createRemoteJWKSet,
  importPKCS8,
  jwtVerify,
} from 'npm:jose@5';

const projectId = Deno.env.get('FIREBASE_PROJECT_ID') ?? 'foundly-mobile';
const serviceAccountB64 = Deno.env.get('FIREBASE_SERVICE_ACCOUNT_B64') ?? '';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });

const firestoreBase =
  `https://firestore.googleapis.com/v1/projects/${projectId}` +
  '/databases/(default)/documents';

const jwks = createRemoteJWKSet(
  new URL(
    'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com',
  ),
);

async function callerUidFrom(request: Request): Promise<string> {
  const header = request.headers.get('Authorization') ?? '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';
  if (!token) throw new Error('missing_token');

  const { payload } = await jwtVerify(token, jwks, {
    issuer: `https://securetoken.google.com/${projectId}`,
    audience: projectId,
  });
  if (!payload.sub) throw new Error('missing_sub');
  return payload.sub;
}

let cachedAccess: { token: string; expiresAt: number } | null = null;

function decodeServiceAccount(): {
  client_email: string;
  private_key: string;
} {
  if (!serviceAccountB64) throw new Error('missing_service_account');

  // Accept either raw JSON (easier when pasted in the dashboard) or base64.
  if (serviceAccountB64.trimStart().startsWith('{')) {
    return JSON.parse(serviceAccountB64);
  }

  const binary = atob(serviceAccountB64.replace(/\s+/g, ''));
  const bytes = Uint8Array.from(binary, (char) => char.charCodeAt(0));
  return JSON.parse(new TextDecoder().decode(bytes));
}

async function googleAccessToken(): Promise<string> {
  if (cachedAccess && cachedAccess.expiresAt > Date.now() + 60_000) {
    return cachedAccess.token;
  }

  const account = decodeServiceAccount();
  const key = await importPKCS8(account.private_key, 'RS256');
  const assertion = await new SignJWT({
    scope:
      'https://www.googleapis.com/auth/firebase.messaging ' +
      'https://www.googleapis.com/auth/datastore',
  })
    .setProtectedHeader({ alg: 'RS256' })
    .setIssuer(account.client_email)
    .setAudience('https://oauth2.googleapis.com/token')
    .setIssuedAt()
    .setExpirationTime('1h')
    .sign(key);

  const response = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!response.ok) {
    throw new Error(`oauth_${response.status}: ${await response.text()}`);
  }

  const data = await response.json();
  const fresh = {
    token: data.access_token,
    expiresAt: Date.now() + (data.expires_in ?? 3600) * 1000,
  };
  cachedAccess = fresh;
  return fresh.token;
}

type FirestoreStringValue = { stringValue?: string };
type FirestoreFields = Record<string, FirestoreStringValue | undefined>;
type FirestoreDocument = { fields?: FirestoreFields };
type FirestoreList = { documents?: FirestoreDocument[] };

async function firestoreGet<T>(
  path: string,
  accessToken: string,
): Promise<T | null> {
  const response = await fetch(`${firestoreBase}/${path}`, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (response.status === 404) return null;
  if (!response.ok) {
    throw new Error(`firestore_${response.status}: ${await response.text()}`);
  }
  return (await response.json()) as T;
}

async function firestoreDelete(path: string, accessToken: string) {
  await fetch(`${firestoreBase}/${path}`, {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${accessToken}` },
  });
}

function text(fields: FirestoreFields | undefined, name: string): string {
  return fields?.[name]?.stringValue ?? '';
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: cors });
  }
  if (request.method !== 'POST') {
    return json({ error: 'method_not_allowed' }, 405);
  }

  try {
    const callerUid = await callerUidFrom(request);
    const body = await request.json().catch(() => ({}));
    const recipientUid = `${body.recipientUid ?? ''}`;
    const notificationId = `${body.notificationId ?? ''}`;

    if (!recipientUid || !notificationId) {
      return json({ error: 'missing_parameters' }, 400);
    }

    const accessToken = await googleAccessToken();

    const notification = await firestoreGet<FirestoreDocument>(
      `users/${encodeURIComponent(recipientUid)}/notifications/` +
        encodeURIComponent(notificationId),
      accessToken,
    );
    if (!notification) {
      return json({ error: 'notification_not_found' }, 404);
    }
    if (text(notification.fields, 'fromUid') !== callerUid) {
      return json({ error: 'forbidden' }, 403);
    }

    const title = text(notification.fields, 'title') || 'Foundly';
    const message = text(notification.fields, 'body') || '';
    const chatId = text(notification.fields, 'chatId');
    const type = text(notification.fields, 'type');

    const devices = await firestoreGet<FirestoreList>(
      `users/${encodeURIComponent(recipientUid)}/devices?pageSize=300`,
      accessToken,
    );
    const tokens: string[] = (devices?.documents ?? [])
      .map((doc) => text(doc.fields, 'token'))
      .filter((token) => token.length > 0);

    if (tokens.length === 0) {
      return json({ sent: 0, skipped: 'no_devices' });
    }

    let sent = 0;
    const failed: Array<{ status: number; error: string }> = [];

    for (const token of tokens) {
      const response = await fetch(
        `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
        {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${accessToken}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            message: {
              token,
              notification: { title, body: message },
              data: { type, chatId, notificationId },
              android: { priority: 'high' },
              webpush: {
                fcmOptions: {
                  link: 'https://foundly-mobile.web.app/notifications',
                },
              },
            },
          }),
        },
      );

      if (response.ok) {
        sent += 1;
        continue;
      }

      const error = await response.text();
      failed.push({ status: response.status, error });

      // Clean up tokens the device no longer owns.
      if (
        response.status === 404 ||
        error.includes('UNREGISTERED')
      ) {
        await firestoreDelete(
          `users/${encodeURIComponent(recipientUid)}/devices/` +
            encodeURIComponent(token),
          accessToken,
        );
      }
    }

    return json({ sent, failed: failed.length });
  } catch (error) {
    const message = error instanceof Error ? error.message : `${error}`;
    const status = message === 'missing_token' ? 401 : 500;
    return json({ error: message }, status);
  }
});
