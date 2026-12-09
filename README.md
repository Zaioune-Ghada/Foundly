# Foundly

Flutter app for QR item tags, a lost-and-found community feed and finder chats.

- **Firebase** — auth, Firestore, notifications.
- **Supabase Storage** — media only (`foundly-media` private bucket, signed URLs).
- **Supabase Edge Function** — sends FCM push (optional; in-app notifications work without it).

## Run

```powershell
flutter pub get
flutter run -d chrome      # or: flutter run
```

Web push is optional; add the VAPID key at build time:

```powershell
flutter run -d chrome --dart-define=FCM_VAPID_KEY=<key>
```

## Share links (install on a phone)

| Link | What it does |
| --- | --- |
| <https://foundly-mobile.web.app> | Opens the web app (works on iPhone and desktop). |
| <https://foundly-mobile.web.app/apk> | Downloads the Android APK directly. |
| <https://foundly-mobile.web.app/download> | Install page with a Download button and steps. |

Firebase Hosting's free Spark plan refuses to serve `.apk` files, so
`/apk` is a 302 redirect to the file host (configured in `firebase.json`).

Publish a new APK:

```powershell
flutter build apk --release
# upload build\app\outputs\flutter-apk\app-release.apk to the file host
# then update the /apk destination in firebase.json and redeploy
firebase deploy --only hosting
```

The release APK is currently signed with the debug key, which is fine for
side-loading and testing but **not** accepted by Google Play.

## One-time dashboard setup (media)

Images need two things that cannot be done from code:

1. Run [`supabase/storage_policies.sql`](supabase/storage_policies.sql) in the
   Supabase SQL editor (creates the private `foundly-media` bucket policies).
2. Supabase → **Authentication → Third-party auth → Firebase Auth** with
   project ID `foundly-mobile`.

Everything else (upload, signed URLs, cleanup, loading/error fallbacks) is in
the app. Full setup, push and iOS notes: [`supabase/README.md`](supabase/README.md).
