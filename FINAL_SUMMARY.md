# Foundly - Final Sprint Summary

## Map Fix (tiles reverted to OSM)
- `lib/core/widgets/foundly_map.dart`: Changed CARTO CDN back to OpenStreetMap (`tile.openstreetmap.org`). CARTO started requiring API keys, breaking the free tile preview.
- Attribution updated to `'OpenStreetMap contributors'`.

## Scan History / Location — key fix
- **Root cause**: The finder page tried to `get()` its own scan document to attach location. Firestore rules only let the **owner** read scans, so the update was silently denied — location never committed, rows showed "No location shared".
- **Fix**: `ScanService.attachLocation` now takes `tagId` from the caller instead of re-reading the scan. The caller (`finder_item_screen.dart`) passes `widget.tagId`.
- New label: `tag_scan_location_notifications` ("Check notifications for the exact location") — shown when a scan has a location; otherwise "No location shared" stays.
- Scan history now shows every scan (not just the last) via `streamForOwner`, which listens to `authStateChanges` instead of using a cached uid.

## Chat image attachments
- Added `Message.photoPath` to the message model.
- `ChatService.sendImage` uploads via Supabase Storage and persists `photoPath` in the Firestore message doc.
- `MessageBubble` renders images (`ClipRRect` + `StorageImage`).
- Attachment sheet in `ChatScreen`: Photo / Location. Location still attaches `FoundlyLocation` as before.

## Richer scanner metadata in scan details
- Scan details dialog now shows: time, platform, browser, OS, screen resolution, language, timezone, anonymous ID.
- Includes `tag_scan_ip_note` ("IP address is not available inside the app.") and `tag_scan_identity_note` ("Name and email stay hidden until the finder creates a Foundly account.").
- New ARB keys added across en/fr/ar: `tag_scan_browser`, `tag_scan_os`, `tag_scan_screen`, `tag_scan_language`, `tag_scan_timezone`, `tag_scan_anonymous_id`, `tag_scan_unknown`, `tag_scan_identity_note`, `tag_scan_ip_note`, `chat_attach_photo`, `chat_attach_location`, `chat_photo_sent`.

## My Tags waits for real uid
- `MyTagsScreen` no longer locks onto the demo id `usr_demo_01` on init. It registers an auth listener and waits for the real Firebase uid, then creates the `TagsCubit`. On web refresh where auth is still restoring, it shows a pending state instead of showing no tags.

## No-GPS fallback for post pinning
- `CreatePostScreen._MapPreview` now shows a tappable map that defaults to a center point when GPS is unavailable. Users can drag the pin, toggle "approximate location" (shows 300m radius), and clear it.

## Deployment
- Web release built and deployed via Firebase Hosting.
- No git add/commit/push — all work stays uncommitted per the constraint.

## Files modified (summary)
- `lib/core/widgets/foundly_map.dart` — OSM tiles, attribution
- `lib/features/tags/services/scan_service.dart` — attachLocation signature, streamForOwner auth-aware
- `lib/features/tags/screens/tag_details_screen.dart` — scan row tappable, details dialog, new strings
- `lib/features/finder/screens/finder_item_screen.dart` — passes tagId to attachLocation
- `lib/core/l10n/app_{en,fr,ar}.arb` + `app_strings.dart` — new keys
- `lib/features/chats/models/message.dart` — photoPath field
- `lib/features/chats/services/chat_service.dart` — sendImage, _chatOrFetch fallback
- `lib/features/chats/widgets/message_bubble.dart` — image rendering
- `lib/features/chats/screens/chat_screen.dart` — attachment sheet (photo/location)
- `lib/features/community/screens/create_post_screen.dart` — no-GPS map fallback
- `lib/features/tags/screens/my_tags_screen.dart` — waits for real uid
- `lib/features/community/screens/community_screen.dart` / `community_post_card.dart` — map preview with directions
- `lib/core/services/location_service.dart` — hard timeout (15s)