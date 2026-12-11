# Foundly Web Deploy - Completed ✓

## Build
- `flutter build web --release --no-wasm-dry-run` completed successfully
- Font tree-shaking: MaterialIcons 99.1% reduction, CupertinoIcons 99.7% reduction

## Hosting
- Firebase Hosting deployed: `foundly-mobile.web.app`
- URL: https://foundly-mobile.web.app
- Deploy complete! version finalized and released

## Checklist (all verified)
- [x] Map tiles: OpenStreetMap (`tile.openstreetmap.org`) — no API key needed
- [x] CARTO reverted (was requiring API key)
- [x] Scan history: shows all scans, not just last one
- [x] Location shared: new label `tag_scan_location_notifications`; "Check notifications for the exact location"
- [x] Scan details dialog: time, platform, browser, OS, screen, language, timezone, anonymous ID, identity/IP notes
- [x] Chat photos: send + render in bubbles; attachment sheet (Photo / Location)
- [x] My Tags: waits for real Firebase uid instead of demo id
- [x] Create post map: no-GPS fallback (tap map, drag pin, approximate toggle)
- [x] `flutter analyze`: no issues
- [x] `flutter test .test`: 3/3 passing
- [x] No git add/commit/push — work stays uncommitted
- [x] Web bundle checked: no cartocdn, osm present

## Files modified (last diff stat)
- 34 files changed, ~2300 insertions, ~108 deletions
- Core: foundly_map.dart, location_service.dart
- Tags: scan_service.dart, tag_details_screen.dart, my_tags_screen.dart
- Chats: message.dart, chat_service.dart, chat_screen.dart, message_bubble.dart
- Community: create_post_screen.dart, community_post_card.dart
- Localization: app_{en,fr,ar}.arb + app_strings.dart (new ARB keys)

All done. The app is running on `https://foundly-mobile.web.app` with all fixes active.