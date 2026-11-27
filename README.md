# Foundly — Mobile App (Frontend MVP)

Foundly helps people across Algeria recover lost belongings and pets using unique QR tags, a no-install finder web portal, anonymous privacy-first chats, a community lost-and-found feed, and an XP/DZD tag store.

## Team & Supervision

- **Authors:** Zaioune Ghada (Team Leader), Kheddaoui Thiziri, Raheb Maria Ines
- **Supervisors:** Dr. Imad Boucherika, Dr. Karim Hemina

## Tech Stack & Design System

- **Framework:** Flutter (Material 3)
- **Navigation:** `go_router` with public route guards (`/splash`, `/language`, `/login`, `/register`, `/t/:tagId`)
- **Typography:** `Plus Jakarta Sans` (Latin) & `Cairo` (Arabic RTL) via `google_fonts`
- **Localization:** Custom trilingual service (`AR` right-to-left, `FR`, `EN`) in `lib/core/l10n/app_strings.dart`
- **Palette:** `FoundlyColors` (`#011C6D` Midnight, `#0A2FA0` Royal, `#0A5BF0` Electric, `#3DB8F7` Sky, `#E8F3FF` Mist, `#F4F8FE` Ice)

## Project Structure

- `lib/core/l10n/app_strings.dart` — AR / FR / EN translations
- `lib/core/routes/app_routes.dart` — GoRouter routes & auth redirects
- `lib/core/services/locale_service.dart` — Active locale & RTL notifier
- `lib/core/theme/` — `app_colors.dart` & `app_theme.dart`
- `lib/core/utils/validators.dart` — Form validation rules
- `lib/core/widgets/app_button.dart` — Reusable primary & secondary buttons
- `lib/features/auth/` — Splash, Language, Login, Register, `AppUser`, `AuthService`
- `lib/features/profile/` — Profile Hub, Edit Profile, Privacy, Orders, Notifications, Rewards, Drawer

## Getting Started

```bash
flutter pub get
flutter run -d chrome
```
