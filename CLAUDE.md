# starter_core_mobile — Claude Instructions

## Project

Flutter mobile app (Android + iOS) for **starter-core** Jakarta EE backend.
Backend lives at `/home/mihailo-jankovic/NetBeansProjects/starter-core`.

## Commands

```bash
flutter pub get          # install deps
flutter analyze          # static analysis (must be clean before commit)
flutter run              # run on connected device/emulator
flutter build apk        # Android release
flutter build ios        # iOS release
```

## Tech Stack

- Flutter 3.x, Dart >=3.0.0
- `google_fonts` — Inter (body) + JetBrainsMono (labels/mono)
- `dio` — HTTP client with Bearer token interceptor
- `shared_preferences` — role, fullName, userId, onboarding state
- `flutter_secure_storage` — JWT + refresh token (Keystore/Keychain)
- `cached_network_image` — avatar caching; `CachedNetworkImage.evictFromCache()` on upload/delete
- `image_picker` — avatar upload

## Project Structure

```
lib/
  main.dart                        ← StatefulWidget root, login/logout state
  theme/
    app_theme.dart                 ← AppColors, AppTheme (admin dark / user lighter)
    app_tokens.dart                ← AppSpacing, AppRadius, AppType, AppShadow
  widgets/
    role_colors.dart               ← RoleColors, RoleColorsProvider (InheritedWidget)
    common.dart                    ← StatCard, ListRow, SurfaceCard, EmptyState...
  services/
    auth_service.dart              ← Singleton: token/role/onboarded (SharedPreferences)
    api_service.dart               ← Singleton: Dio client, all API calls
  models/
    user.dart                      ← User model with fromJson/toJson
  screens/
    index_screen.dart              ← Landing
    onboarding_screen.dart         ← 3-step onboarding
    login_screen.dart              ← Login form; Registruj se → RegisterScreen
    complete_profile_screen.dart   ← Force password change on first login
    shell_screen.dart              ← Bottom nav shell (IndexedStack)
    auth/
      register_screen.dart         ← Self-registration; shows requiresVerification success state
    admin/
      dashboard_screen.dart        ← Admin dashboard with 7 stat cards
      users_screen.dart            ← Users list + stats + search + filters + pagination + FAB
      edit_user_screen.dart        ← Create/edit user
      user_detail_screen.dart      ← User detail: locked badge, unlock, activate/deactivate, reset pw, delete
      audit_log_screen.dart        ← Audit log with pagination + eventType filter chips
      settings_screen.dart         ← App settings: registration + email verification toggles
    user/
      home_screen.dart             ← Home with hero card + quick actions
    shared/
      profile_screen.dart          ← Profile view
      profile_edit_screen.dart     ← Edit profile + change password + avatar upload/delete
      access_denied_screen.dart    ← 403 screen
```

## Design Rules

**Never hardcode colors, spacing, or radius.** Always use tokens:
```dart
color: RoleColorsProvider.of(context).accent   // ✓
color: const Color(0xFF8B7FE8)                 // ✗

padding: EdgeInsets.all(AppSpacing.lg)         // ✓
padding: EdgeInsets.all(16)                    // ✗
```

Three roles — superadmin (purple accent), admin (dark, indigo accent), user (lighter, teal accent).
All colors accessed via `RoleColorsProvider.of(context)` (InheritedWidget — wraps `MaterialApp` in `main.dart`, NOT just shell — so Navigator-pushed routes can access it too).
`AppType.monoLabel` and `AppType.monoTiny` are getters (GoogleFonts — not const).

## API — Backend

Base URL configured in `lib/config.dart`. Default for Android emulator: `http://10.0.2.2:8081/api`.
Dev run (Chrome): `flutter run -d chrome --dart-define=API_URL=http://localhost:8081/api`

**Dev credentials:** `admin` / `admin` (ADMIN) · `admin@example.com` / `admin123` (ADMIN)

**Login field:** backend expects `identifier` (email or username), not `email`.

**Response format (all endpoints):**
```json
{ "ok": true,  "data": { ... } }
{ "ok": false, "error": "message" }
```

**Auth:** Bearer token in `Authorization: Bearer <token>` header (set by Dio interceptor).
**Refresh token:** `POST /api/auth/refresh` with `{ "refreshToken": "..." }`.

### Endpoint map

| Method | Path | Purpose |
|--------|------|---------|
| POST | `/api/auth/login` | Login → `{ token, refreshToken, role, mustChangePassword, user }` |
| DELETE | `/api/auth/logout` | Logout (revoke token) |
| POST | `/api/auth/refresh` | Refresh access token |
| GET | `/api/me` | Current user profile |
| PUT | `/api/me/fullname` | Update name: `{ fullName }` |
| PUT | `/api/me/email` | Update email: `{ email }` |
| PUT | `/api/me/password` | Change password: `{ currentPassword, newPassword }` |
| POST | `/api/me/avatar` | Upload avatar (multipart, max 2MB) |
| DELETE | `/api/me/avatar` | Delete avatar |
| GET | `/api/avatar/{userId}` | Get avatar image (public) |
| GET | `/api/admin/dashboard` | Stats: total/active/inactive/admin/pendingOnboarding |
| GET | `/api/admin/users` | Users list: `?search=&role=&status=&page=&size=` |
| POST | `/api/admin/users` | Create user: `{ email, password, role, fullName? }` |
| GET | `/api/admin/users/{id}` | Get user by ID |
| PUT | `/api/admin/users/{id}` | Update: `{ fullName?, email?, role? }` |
| POST | `/api/admin/users/{id}/activate` | Activate user |
| POST | `/api/admin/users/{id}/deactivate` | Deactivate user |
| POST | `/api/admin/users/{id}/reset-password` | Admin sets new password: `{ newPassword }` |
| POST | `/api/admin/users/{id}/unlock` | Clear account lockout |
| DELETE | `/api/admin/users/{id}` | Delete user |
| GET | `/api/admin/audit-log` | Audit log: `?page=&size=&eventType=` (max 100) |
| GET | `/api/admin/settings` | App settings: `{ registrationEnabled, emailVerificationEnabled }` |
| PUT | `/api/admin/settings` | Update settings (partial): `{ registrationEnabled?, emailVerificationEnabled? }` |
| POST | `/api/auth/register` | Self-registration (public): `{ email, password, fullName? }` → `{ requiresVerification }` |

## Navigation Flow

```
Index → (first time) Onboarding → Login → Shell
Index → (returning + token valid) → Shell directly

Shell (admin/superadmin): [Dashboard] [Korisnici] [Audit log] [Podešavanja] [Profil]
Shell (user):             [Početna]  [Profil]
```

## Error handling

`lib/services/api_errors.dart` — `friendlyError(e)` maps any caught object to a Serbian string.
Use in every `catch` block instead of hardcoded strings:
```dart
} catch (e) {
  setState(() { _error = friendlyError(e); _loading = false; });
}
```

## Patterns — common pitfalls fixed

- `TapGestureRecognizer` u `TextSpan` → store kao field, dispose u `dispose()`; ne kreirati inline u `build()`
- `TextEditingController` kreiran za dialog → `ctrl.dispose()` odmah posle `await showDialog()`
- `setState` u `catch` bloku → uvek `if (mounted) setState(...)`
- `on ApiException` / `on Exception` → koristiti `catch (e)` + `friendlyError(e)` svuda
- Token refresh race: `_refreshing` guard u Dio interceptoru — simultani 401-ovi ne okidaju dvostruki refresh

## Known Gaps (see PLAN.md)

Phases 1–8 (partial) done. Remaining:

- **8.4** Offline / no-network banner (`connectivity_plus`)
- **8.5** Admin — delete-with-undo snackbar pattern
- **8.7** Dark/light mode toggle
- **8.8** Biometric re-auth on app resume
- **8.9** Localization (l10n) — extract Serbian strings to ARB
