# starter_core_mobile

Flutter mobile app for the [starter-core](../starter-core) Jakarta EE 10 backend.

## Setup

```bash
flutter pub get
flutter analyze
```

## Running

```bash
# Web (Chrome) — fastest for dev, no emulator needed
flutter run -d chrome --dart-define=API_URL=http://localhost:8081/api

# Android emulator (10.0.2.2 → host localhost)
flutter run -d emulator-5554 --dart-define=API_URL=http://10.0.2.2:8081/api

# iOS simulator
flutter run -d iPhone --dart-define=API_URL=http://localhost:8081/api
```

## Dev credentials

| identifier | password | role |
|---|---|---|
| `admin` | `admin` | ADMIN |
| `admin@example.com` | `admin123` | ADMIN |

## Tech stack

- Flutter 3.x / Dart >=3.0.0
- `google_fonts` — Inter (body) + JetBrains Mono (labels/mono)
- `dio` — HTTP client with Bearer token + auto-refresh interceptor
- `shared_preferences` — role, fullName, userId, onboarding state
- `flutter_secure_storage` — JWT + refresh token (Keystore/Keychain)
- `cached_network_image` — avatar caching with eviction on upload/delete
- `image_picker` — avatar upload

## Features

### Auth
- Login with email or username (`identifier` field)
- JWT + refresh token; auto-refresh on 401 via Dio interceptor
- 3-step onboarding (first run only)
- Force password change on first login

### Roles
Three roles with distinct themes and navigation:
- **superadmin** — purple accent, full admin access
- **admin** — indigo accent, full admin access
- **user** — teal accent, personal profile only

### Admin screens
- **Dashboard** — 7 stat cards (total/active/inactive/admin/regular/superadmin/pending)
- **Korisnici** — paginated user list (20/page), search with debounce, role + status filters, create/edit/delete, reset password, activate/deactivate; tapping opens detail screen
- **Detalji korisnika** — role badge, status dot, locked badge + unlock button, activate/deactivate, reset password, delete
- **Audit log** — paginated event log with action-type filter chips
- **Podešavanja** — registration + email verification toggles
- **Profil** — view + edit profile, change password, avatar upload + delete

### User screens
- **Početna** — greeting with name, quick actions
- **Profil** — same as admin profile

### Auth extras
- Self-registration screen (`RegisterScreen`) with email verification notice
- Account lockout: HTTP 423 → friendly Serbian message

### Cross-cutting
- Pull-to-refresh on all list screens
- Friendly Serbian error messages for all failure modes (network, 401/403/409/423/5xx)
- Design system via `RoleColors` tokens — no hardcoded colors or spacing
- JWT in secure storage (Keystore/Keychain); avatars cached via `cached_network_image`

## Backend

REST API at `http://localhost:8081/api`. All responses: `{ "ok": true, "data": {...} }`.  
See `lib/config.dart` for URL configuration. See `CLAUDE.md` for full endpoint map.

## What's not done yet

See `PLAN.md` for full status. Remaining:
- Offline detection banner (`connectivity_plus`)
- Delete-with-undo snackbar pattern
- Dark/light mode toggle
- Biometric re-auth
- Localization (l10n)
