# Development Plan — starter_core_mobile

## Phase 1 — API wiring ✅ DONE

### 1.1 Fix ApiService response format
Backend wraps all responses in `{ "ok": true, "data": {...} }`.
Current code reads `res.data` directly — will break on real backend.

**Fix in `lib/services/api_service.dart`:**
```dart
// Helper to unwrap
Map<String, dynamic> _unwrap(Response res) {
  final body = res.data as Map<String, dynamic>;
  if (body['ok'] != true) throw ApiException(body['error'] as String? ?? 'Greška');
  return body['data'] as Map<String, dynamic>? ?? {};
}
```
Apply to every method that reads `res.data`.

### 1.2 Fix logout — DELETE not POST
Current: `POST /api/auth/logout`
Correct: `DELETE /api/auth/logout`

### 1.3 Fix me update — split into 3 calls
Current: `PUT /api/me` (doesn't exist on backend)
Correct:
- `PUT /api/me/fullname` — `{ fullName }`
- `PUT /api/me/email` — `{ email }`
- `PUT /api/me/password` — `{ currentPassword, newPassword }`

Fix in `ApiService` + `ProfileEditScreen`.

### 1.4 Fix admin users — activate/deactivate
Current: `updateUser(id, { status: 'active'|'inactive' })` — backend ignores status field on PUT.
Correct: dedicated endpoints:
- `POST /api/admin/users/{id}/activate`
- `POST /api/admin/users/{id}/deactivate`

Fix in `EditUserScreen` toggle switch + `ApiService`.

### 1.5 Fix admin users — create user fields
Current: `{ firstName, lastName, email, role, status }`
Correct: `{ email, password, role, fullName? }` (backend has no firstName/lastName split)
Need to:
- Merge first+last into `fullName` in `EditUserScreen`
- Add password field for create mode
- `User.fromJson` — map `fullName` to split parts (or keep fullName as one field)

### 1.6 Fix audit log endpoint path
Current: `GET /api/audit-log`
Correct: `GET /api/admin/audit-log`

---

## Phase 2 — Token refresh ✅ DONE (interceptor + AuthService refresh flow wired in Phase 1)

### 2.1 Add refresh token storage
`AuthService.saveAuth()` — also save `refreshToken` to SharedPreferences.

### 2.2 Dio interceptor: auto-refresh on 401
In `ApiService._dio` error interceptor:
- On 401 → call `POST /api/auth/refresh` with saved refreshToken
- If refresh succeeds → retry original request with new token
- If refresh fails → logout (clear token, pop to login)

### 2.3 LoginScreen — save refreshToken from login response
`res['refreshToken']` → `AuthService.saveAuth(token:, refreshToken:, role:)`

---

## Phase 3 — Avatar ✅ DONE

### 3.1 ApiService — upload avatar
```dart
Future<void> uploadAvatar(File file) async {
  final formData = FormData.fromMap({
    'avatar': await MultipartFile.fromFile(file.path),
  });
  final res = await _dio.post('/me/avatar', data: formData);
  _unwrap(res);
}
```
Need `dio` already included — just add `MultipartFile` usage.

### 3.2 Avatar display in Profile + Users list
`GET /api/avatar/{userId}` returns image bytes.
- Use `NetworkImage` with auth header via `Dio` or use `cached_network_image` package.
- Fallback to initials avatar when no image.

### 3.3 ProfileEditScreen — wire upload button
Currently `onPressed: () {}`. Hook into `ImagePicker` + `uploadAvatar()`.
Add `image_picker` package.

### 3.4 UsersScreen — show avatars in user rows
Replace `InitialsAvatar` with `NetworkAvatarWidget` that tries image first.

---

## Phase 4 — Admin dashboard screen

### 4.1 New screen: `lib/screens/admin/dashboard_screen.dart`
Calls `GET /api/admin/dashboard` → returns:
```json
{ "totalUsers": 247, "activeUsers": 231, "inactiveUsers": 4, "adminCount": 3, "pendingOnboarding": 12 }
```
Show stat cards + recent activity placeholder.

### 4.2 Replace UsersScreen as first tab OR add as separate tab
Admin tabs: [Dashboard] [Korisnici] [Audit log] [Profil]

### 4.3 UsersScreen — fix stats
Currently counts from loaded page only. 
Fix: load `/api/admin/dashboard` for correct totals.

---

## Phase 5 — UX improvements

### 5.1 Error handling — user-friendly messages
Map HTTP status codes → Serbian messages:
- 401 → "Sesija istekla. Prijavi se ponovo."
- 403 → Navigate to AccessDeniedScreen
- 409 → "Email adresa već postoji."
- 500 → "Greška servera. Pokušaj ponovo."

### 5.2 Pull-to-refresh
Add `RefreshIndicator` to `UsersScreen` and `AuditLogScreen`.

### 5.3 LoginScreen — auto-detect role from response
After login, update logo label from 'ADMIN' to actual role.
(Currently hardcoded 'ADMIN' in `_Logo` widget.)

### 5.4 ProfileScreen — load real data
Currently shows hardcoded "Administrator" / "Korisnik".
Load from `GET /api/me` on screen init.

### 5.5 HomeScreen — show real user name
Replace "Zdravo, Korisniče" with actual name from `AuthService` or cached `/api/me` response.

### 5.6 Search debounce in UsersScreen
Currently calls API on every keystroke. Add 400ms debounce.

---

## Phase 6 — Android & iOS config ✅ DONE

### 6.1 Android — network permissions
`android/app/src/main/AndroidManifest.xml` — add:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```
For HTTP (not HTTPS) in dev, add:
```xml
android:usesCleartextTraffic="true"
```
in `<application>` tag (dev only, remove for release).

### 6.2 iOS — network config
`ios/Runner/Info.plist` — for dev HTTP:
```xml
<key>NSAppTransportSecurity</key>
<dict><key>NSAllowsArbitraryLoads</key><true/></dict>
```
Remove for release, use HTTPS.

### 6.3 App icon + name
- Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- App name: `android/app/src/main/AndroidManifest.xml` → `android:label`
- iOS: `ios/Runner/Info.plist` → `CFBundleDisplayName`

### 6.4 Change base URL for dev vs prod
Add `lib/config.dart`:
```dart
class Config {
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8080/api', // Android emulator → localhost
  );
}
```
`10.0.2.2` = Android emulator loopback to host machine.
iOS simulator uses `localhost` directly.

---

## Phase 7 — Nice to have

- [ ] `flutter_secure_storage` — store JWT in secure keychain instead of SharedPreferences
- [ ] `cached_network_image` — cache avatars
- [ ] Dark/light mode switch (base is dark-only now)
- [ ] Localization (l10n) — strings currently hardcoded in Serbian
- [ ] Biometric auth on token refresh
- [ ] Push notifications (FCM)
- [ ] Offline detection banner

---

## Priority order

```
Phase 1  ← blocker, nothing works without this
Phase 2  ← needed for real sessions
Phase 6  ← needed to run on device (especially Android network)
Phase 3  ← avatar (visible feature)
Phase 4  ← admin dashboard
Phase 5  ← UX polish
Phase 7  ← nice to have
```
