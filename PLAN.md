# Development Plan — starter_core_mobile

## Phase 1 — API wiring ✅ DONE

- Unwrap `{ "ok": true, "data": {...} }` response format in all `ApiService` methods
- Fix logout: `DELETE /api/auth/logout` (was POST)
- Fix me update: split into 3 calls (`/me/fullname`, `/me/email`, `/me/password`)
- Fix admin activate/deactivate: use dedicated endpoints (`/activate`, `/deactivate`)
- Fix create user fields: `{ email, password, role, fullName? }` (no firstName/lastName split)
- Fix audit log path: `GET /api/admin/audit-log` (was `/api/audit-log`)
- Fix login field: backend expects `identifier`, not `email`
- Fix JSON int cast: `(json['id'] as num).toInt()` — web Flutter returns `num`
- Fix catch blocks: bare `catch (e)` instead of `on Exception` (Dart `Error` not caught by latter)

---

## Phase 2 — Token refresh ✅ DONE

- `AuthService.saveAuth()` — persist `refreshToken` to SharedPreferences
- Dio interceptor: auto-refresh on 401 → retry original request with new token; logout on failure
- `LoginScreen` — save `refreshToken` from login response

---

## Phase 3 — Avatar ✅ DONE

- `ApiService.uploadAvatar()` — multipart POST `/me/avatar`
- `ApiService.deleteAvatar()` — DELETE `/me/avatar`
- `UserAvatar` widget — tries `GET /api/avatar/{userId}` with Dio auth headers, fallback to initials
- `ProfileEditScreen` — `ImagePicker` + upload button wired
- `UsersScreen` — avatar in each user row

---

## Phase 4 — Admin dashboard ✅ DONE

- `DashboardScreen` — calls `GET /api/admin/dashboard`
- Shows 7 stat cards: total/active/inactive/admin/regular/superadmin/pendingOnboarding
- Pull-to-refresh
- Added as first admin tab; admin tabs now: [Dashboard] [Korisnici] [Audit log] [Profil]

---

## Phase 5 — UX improvements ✅ DONE

- **Pull-to-refresh** — `RefreshIndicator` on `UsersScreen` and `AuditLogScreen`
- **Search debounce** — 400ms timer in `UsersScreen` before API call
- **Real user name on home** — `HomeScreen` reads `AuthService.fullName`
- **Real profile data** — `ProfileScreen` loads from `GET /api/me` on init
- **Auto-detect role** — login response role normalized via `User.normalizeRole()`
- **Pagination on users list** — page size 20, "Učitaj više" button, `_hasMore` state
- **Role + status filters** — two chip rows (Sve uloge / User / Admin / Superadmin; Svi statusi / Aktivni / Pozvani / Suspendovani), toggle behavior, trigger reload
- **Error handling utility** — `lib/services/api_errors.dart` `friendlyError(e)`:
  - `DioException` timeout → "Nema odgovora od servera."
  - connection error → "Nema veze sa serverom."
  - 401 → "Sesija istekla. Prijavi se ponovo."
  - 403 → "Nedozvoljen pristup."
  - 409 → "Email već postoji."
  - 5xx → "Greška servera. Pokušaj ponovo."
  - `ApiException` → backend message directly
  - Applied in `UsersScreen`, `EditUserScreen`, `ProfileEditScreen`
- **Inline error banner** in `UsersScreen` with "Pokušaj ponovo" retry link

---

## Phase 6 — Android & iOS config ✅ DONE

- Android: `INTERNET` permission + `usesCleartextTraffic="true"` (dev)
- iOS: `NSAllowsArbitraryLoads` in `Info.plist` (dev)
- `lib/config.dart` with `String.fromEnvironment('API_URL')` — override per target
- Default: `http://localhost:8081/api` (web/desktop); override for emulator/device

---

## Phase 7 — Superadmin support ✅ DONE

- `AppColors.superadmin*` — purple accent colors (`#A78BFA`)
- `AppTheme.superadmin()` — MaterialTheme with purple accent
- `RoleColors.superadmin` — maps to purple accent tokens
- `main.dart` — three-way theme switch: superadmin / admin / user
- `EditUserScreen._RolePicker` — shows Superadmin option when caller is superadmin
- `UsersScreen._UserRow` — distinct badge colors for admin vs superadmin
- `RoleColorsProvider` moved above `MaterialApp` — accessible from all Navigator-pushed routes

---

## Phase 8 — Remaining / next steps

### 8.1 Audit log pagination + filters
`AuditLogScreen` currently loads page 0 only (no "Učitaj više").
- Add same load-more pattern as `UsersScreen`
- Optional: filter by action type (LOGIN, CREATE_USER, UPDATE_USER, DELETE_USER…)

### 8.2 `flutter_secure_storage` for JWT
Currently `SharedPreferences` stores JWT + refreshToken in plain text.
- Add `flutter_secure_storage` package
- Migrate `AuthService` to use secure keychain on iOS / Keystore on Android
- SharedPreferences OK for non-sensitive state (role, onboarding flag)

### 8.3 Cached network images for avatars
`UserAvatar` currently re-fetches from network on every render.
- Add `cached_network_image` or implement a simple in-memory/disk cache
- Invalidate cache on avatar upload/delete

### 8.4 Offline / no-network banner
No indicator when device has no connectivity.
- Use `connectivity_plus` package
- Show dismissible banner at top of shell when offline
- Retry pending requests on reconnect

### 8.5 Admin — delete user with undo
Currently delete is immediate with a confirm dialog.
- Replace with a snackbar + undo action (deactivate first, delete on snackbar dismiss)
- Or keep current confirm dialog but add SnackBar feedback after success

### 8.6 Admin — user detail / read-only view
Currently tapping a user goes directly to edit form.
- Add a detail screen (`UserDetailScreen`) as the tap target
- "Izmeni" button opens edit form from detail screen
- Cleaner UX — less accidental edits

### 8.7 Dark / light mode toggle
App is dark-only now.
- Add `AppTheme.adminLight()` and `AppTheme.userLight()` variants
- Persist preference in `SharedPreferences`
- Toggle in profile screen

### 8.8 Biometric authentication
Re-authenticate with fingerprint / Face ID instead of password on app resume.
- `local_auth` package
- Trigger after configurable inactivity timeout (e.g. 5 min)

### 8.9 Localization (l10n)
All strings hardcoded in Serbian.
- `flutter_localizations` + `intl`
- Extract strings to ARB files
- Add English as second locale

### 8.10 Push notifications
- FCM (`firebase_messaging`) for admin event notifications
- Backend would need to send FCM tokens to a notification service

---

## Status summary

| Phase | Status |
|-------|--------|
| 1 — API wiring | ✅ Done |
| 2 — Token refresh | ✅ Done |
| 3 — Avatar | ✅ Done |
| 4 — Dashboard | ✅ Done |
| 5 — UX (pagination, filters, errors) | ✅ Done |
| 6 — Android/iOS config | ✅ Done |
| 7 — Superadmin support | ✅ Done |
| 8 — Remaining proposals | ☐ Not started |
