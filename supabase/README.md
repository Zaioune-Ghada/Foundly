# Foundly — Supabase media + push 

Firebase stays the source of truth for auth, Firestore data and notifications.
Supabase is used for two free-plan services only:

| Need | Where | Why |
| --- | --- | --- |
| Tag / post / profile images | Supabase Storage | Firebase Storage is not included in the Spark (free) plan |
| Sending FCM push | Supabase Edge Function | A trusted server is required; Firebase Cloud Functions need Blaze |

Everything below is one-time setup in the dashboards. No paid plan is needed.

---

## 1. Media bucket (`foundly-media`)

In **Supabase → SQL Editor**, run [`storage_policies.sql`](./storage_policies.sql).

The bucket stays **private** — never toggle “Public bucket”. Firestore stores
only the storage path (`photoPath` / `photoPaths`); the app calls
`SupabaseStorageService.getFileUrl()` to get a short-lived signed URL when it
displays a picture, and caches that URL in memory for the session.

Policies:

- **Read** is allowed to `anon` and `authenticated` because tag pictures are
  shown to anonymous finders and community pictures are public in the feed.
  Reads still go through the Storage API + signed URL; there is no public URL.
- **Insert / update / delete** only inside the uploader's own
  `{firebaseUid}/…` folder, checked from the JWT `sub` claim.

Uploads look like:

```
{firebaseUid}/{timestamp}_tag_TAG-1234.jpg
{firebaseUid}/{timestamp}_post_<postId>_0.jpg
{firebaseUid}/{timestamp}_avatar.jpg
```

Shared **chat attachments** do not exist in the current app (chat messages are
text-only). If they are added later, they can reuse the read policy above; for
stricter participant-only access, add an ACL column/table or sign URLs through
an Edge Function instead of widening RLS.

## 2. Firebase third-party auth in Supabase

Without this, Supabase rejects the Firebase ID token that the app sends.

1. Supabase dashboard → **Authentication → Third-party auth → Add integration**.
2. Choose **Firebase Auth**.
3. Project ID: `foundly-mobile`.

Nothing else is required: the app already passes a Firebase ID token through
`Supabase.initialize(accessToken: …)` in `lib/main.dart`.

## 3. Service account for the Edge Function

The function needs to read Firestore (notification text, device tokens) and call
FCM HTTP v1.

1. Firebase console → **Project settings → Service accounts → Generate new
   private key**. A `.json` file is downloaded. Keep it private.
2. Base64-encode it (PowerShell):

   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\foundly-mobile-firebase-adminsdk.json"))
   ```

   (Raw JSON also works — the function accepts either form.)

## 4. Deploy `send-push`

Dashboard route (no Docker or CLI needed):

1. Supabase dashboard → **Edge Functions → Deploy a new function**.
2. Name: `send-push`.
3. Paste [`functions/send-push/index.ts`](./functions/send-push/index.ts).
4. **Turn off “Verify JWT”** — the function verifies the Firebase token itself.
5. Add secrets (**Edge Functions → Secrets**):

   | Name | Value |
   | --- | --- |
   | `FIREBASE_SERVICE_ACCOUNT_B64` | the base64 string from step 3 |
   | `FIREBASE_PROJECT_ID` | `foundly-mobile` (optional, this is the default) |

CLI route, if you have the Supabase CLI:

```powershell
supabase functions deploy send-push --no-verify-jwt --project-ref sgayfazephwzeiqvqszm
supabase secrets set FIREBASE_SERVICE_ACCOUNT_B64="..." --project-ref sgayfazephwzeiqvqszm
```

How it stays safe:

- The caller's Firebase ID token is verified against Google's public keys.
- The function reads the notification document from Firestore and requires
  `fromUid == caller`, so a client can only push a notification it wrote.
- Title/body come from Firestore, never from the request body.
- Invalid/expired FCM tokens are deleted from `users/<uid>/devices`.

## 5. Web push

1. Firebase console → **Project settings → Cloud Messaging → Web Push
   certificates → Generate key pair**. Copy the key.
2. Build with it:

   ```powershell
   flutter build web --release --dart-define=FCM_VAPID_KEY=<key>
   ```

`web/firebase-messaging-sw.js` is served from the site root and handles push
while the tab is closed. It contains only the public web config.

## 6. Android

`android/app/google-services.json` already exists and
`POST_NOTIFICATIONS` is declared in `AndroidManifest.xml`. Test on a device or
an emulator with Google Play services.

## 7. iOS (when you build it)

1. Add `ios/Runner/GoogleService-Info.plist` (Firebase console → add iOS app).
2. Xcode → Runner target → **Signing & Capabilities**: add **Push
   Notifications** and **Background Modes → Remote notifications**.
3. Firebase console → **Project settings → Cloud Messaging → Apple app
   configuration**: upload the APNs auth key (`.p8`).

The Dart side already requests permission and registers the APNs/FCM token.

## 8. Deploy Firebase rules and hosting

```powershell
firebase deploy --only firestore:rules
flutter build web --release --dart-define=FCM_VAPID_KEY=<key>
firebase deploy --only hosting
```

The `users/{uid}/devices` rule only allows the owner to read/write; the Edge
Function uses the Admin SDK, which bypasses rules.
