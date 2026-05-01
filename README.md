# starter_core_mobile

Flutter mobile app for the [starter-core](../starter-core) Jakarta EE backend.

## Setup

```bash
flutter pub get
flutter analyze
```

## Running

```bash
# Web (Chrome) — dev
flutter run -d chrome --dart-define=API_URL=http://localhost:8081/api

# Android emulator (uses 10.0.2.2 → host localhost)
flutter run -d emulator-5554

# iOS simulator
flutter run -d iPhone --dart-define=API_URL=http://localhost:8081/api
```

## Dev credentials (seed data)

| identifier | password | role |
|---|---|---|
| `admin` | `admin` | ADMIN |
| `admin@example.com` | `admin123` | ADMIN |
| `user@example.com` | *(PBKDF2, unknown)* | REGULAR_USER |

## Tech Stack

- Flutter 3.x / Dart >=3.0.0
- `google_fonts` — Inter + JetBrains Mono
- `dio` — HTTP client with Bearer token + auto-refresh interceptor
- `shared_preferences` — JWT, refresh token, role, onboarding state

## Backend

REST API at `http://localhost:8081/api`. All responses: `{ "ok": true, "data": {...} }`.  
Login field: `identifier` (accepts email or username).
