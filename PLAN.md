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

## Phase 8 — Remaining / next steps ✅ (partial)

### 8.1 Audit log pagination + filters ✅ DONE
- "Učitaj više" load-more pattern (same as `UsersScreen`)
- Action-type filter chips (10 event types + "Sve"); `?eventType=` query param

### 8.2 `flutter_secure_storage` for JWT ✅ DONE
- `flutter_secure_storage ^9.0.0` added
- `AuthService` migrated: JWT + refreshToken → secure storage (Keystore/Keychain)
- SharedPreferences kept for role, fullName, userId, onboarding flag

### 8.3 Cached network images for avatars ✅ DONE
- `cached_network_image ^3.3.0` added
- `UserAvatar` widget uses `CachedNetworkImage`
- `UserAvatar.invalidate(userId)` / `AuthService.invalidateAvatar(userId)` evict cache on upload/delete

### 8.4 Offline / no-network banner
- `connectivity_plus` package
- Dismissible banner at top of shell when offline

### 8.5 Admin — delete user with undo
- Snackbar + undo action pattern (deactivate first, delete on dismiss)

### 8.6 Admin — user detail / read-only view ✅ DONE
- `UserDetailScreen` — avatar, name, email, role badge, status dot, ID chip
- Locked badge + "Otključaj" button when account is locked
- Activate/deactivate toggle, reset password dialog, delete confirm
- "Izmeni" opens `EditUserScreen`; reloads on return

### 8.7 Dark / light mode toggle
- `AppTheme.adminLight()` and `AppTheme.userLight()` variants
- Persist in SharedPreferences, toggle in profile screen

### 8.8 Biometric authentication
- `local_auth` package, trigger after inactivity timeout

### 8.9 Localization (l10n)
- `flutter_localizations` + `intl`, ARB files, English as second locale

---

## Phase 9 — Backend feature parity (done alongside Phase 8)

### Account lockout UI ✅ DONE
- `User.locked` field from `UserResponse.locked` (backend fix)
- `User.status` returns `'locked'` when locked
- `api_errors.dart` maps HTTP 423 → Serbian message
- `UserDetailScreen` shows locked badge + "Otključaj" button → `ApiService.unlockUser(id)`

### Registration ✅ DONE
- `RegisterScreen` — email, password, fullName (optional); success state shows verification notice
- `LoginScreen` "Registruj se" link wired to `RegisterScreen`
- `ApiService.register(email, password, {fullName?})` → `POST /api/auth/register`
- `friendlyError(e)` used in login catch (replaces hardcoded `'Greška: $e'`)

### Admin settings ✅ DONE
- `SettingsScreen` — two toggle rows (registracija, email verifikacija)
- `ApiService.getSettings()` / `updateSettings({registrationEnabled?, emailVerificationEnabled?})`
- Shell admin tabs: [Dashboard] [Korisnici] [Audit log] [**Podešavanja**] [Profil]

### Delete avatar ✅ DONE
- `ProfileEditScreen` shows "Ukloni sliku" button when `_hasAvatar == true`
- Calls `ApiService.deleteAvatar()` then `UserAvatar.invalidate(userId)`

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
| 8.1 — Audit log pagination + filters | ✅ Done |
| 8.2 — Secure storage | ✅ Done |
| 8.3 — Cached avatars | ✅ Done |
| 8.4 — Offline banner | ☐ Todo |
| 8.5 — Delete with undo | ☐ Todo |
| 8.6 — User detail screen | ✅ Done |
| 8.7 — Dark/light mode | ☐ Todo |
| 8.8 — Biometric re-auth | ☐ Todo |
| 8.9 — Localization | ☐ Todo |
| 9 — Backend feature parity (lockout UI, registration, settings, delete avatar) | ✅ Done |
| Code audit fixes (GestureRecognizer leak, mounted checks, ctrl.dispose, error states, refresh race) | ✅ Done |
