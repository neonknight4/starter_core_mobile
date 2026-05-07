import 'package:dio/dio.dart';
import 'auth_service.dart';
import '../config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static final ApiService instance = ApiService._();
  ApiService._();

  static const _baseUrl = Config.baseUrl;

  late final Dio _dio;
  bool _refreshing = false;

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = AuthService.instance.token;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 && !_refreshing) {
          _refreshing = true;
          final refreshed = await _tryRefresh();
          _refreshing = false;
          if (refreshed) {
            final opts = error.requestOptions;
            opts.headers['Authorization'] = 'Bearer ${AuthService.instance.token}';
            try {
              final res = await _dio.fetch(opts);
              handler.resolve(res);
              return;
            } catch (_) {}
          }
          await AuthService.instance.logout();
        }
        handler.next(error);
      },
    ));
  }

  // Unwrap { "ok": true, "data": {...} } — throws ApiException on ok=false
  Map<String, dynamic> _unwrap(Response res) {
    final body = res.data as Map<String, dynamic>;
    if (body['ok'] != true) {
      throw ApiException(body['error'] as String? ?? 'Greška servera');
    }
    return body['data'] as Map<String, dynamic>? ?? {};
  }

  Future<bool> _tryRefresh() async {
    final rt = AuthService.instance.refreshToken;
    if (rt == null) return false;
    try {
      final res = await Dio().post(
        '$_baseUrl/auth/refresh',
        data: {'refreshToken': rt},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      final data = _unwrapRaw(res);
      final newToken = data['token'] as String?;
      if (newToken != null) {
        await AuthService.instance.updateToken(newToken);
        return true;
      }
    } catch (_) {}
    return false;
  }

  Map<String, dynamic> _unwrapRaw(Response res) {
    final body = res.data as Map<String, dynamic>;
    if (body['ok'] != true) throw ApiException(body['error'] as String? ?? 'Greška');
    return body['data'] as Map<String, dynamic>? ?? {};
  }

  // ── Auth ──────────────────────────────────────────────────────────────────

  /// Returns: { token, refreshToken, user: { id, email, fullName, role, active, mustChangePassword, hasAvatar } }
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {
      'identifier': email,
      'password': password,
    });
    return _unwrap(res);
  }

  Future<void> logout() async {
    try {
      await _dio.delete('/auth/logout');
    } catch (_) {}
    await AuthService.instance.logout();
  }

  // ── Me ────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getMyProfile() async {
    final res = await _dio.get('/me');
    return _unwrap(res);
  }

  Future<void> updateMyFullName(String fullName) async {
    final res = await _dio.put('/me/fullname', data: {'fullName': fullName});
    _unwrap(res);
  }

  Future<void> updateMyEmail(String email) async {
    final res = await _dio.put('/me/email', data: {'email': email});
    _unwrap(res);
  }

  Future<void> updateMyPassword(String currentPassword, String newPassword) async {
    final res = await _dio.put('/me/password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    _unwrap(res);
  }

  Future<void> uploadAvatar(String filePath) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(filePath, filename: 'avatar.jpg'),
    });
    final res = await _dio.post('/me/avatar', data: formData);
    _unwrap(res);
  }

  Future<void> deleteAvatar() async {
    final res = await _dio.delete('/me/avatar');
    _unwrap(res);
  }

  // ── Admin dashboard ───────────────────────────────────────────────────────

  /// Returns: { totalUsers, activeUsers, inactiveUsers, adminUsers, regularUsers, superadminUsers, pendingOnboarding }
  Future<Map<String, dynamic>> getDashboard() async {
    final res = await _dio.get('/admin/dashboard');
    return _unwrap(res);
  }

  // ── Users (admin) ─────────────────────────────────────────────────────────

  /// Returns: { items: [...], total, page, pageSize }
  Future<Map<String, dynamic>> getUsers({
    int page = 0,
    int size = 20,
    String? search,
    String? role,
    String? status,
  }) async {
    final res = await _dio.get('/admin/users', queryParameters: {
      'page': page,
      'size': size,
      if (search != null && search.isNotEmpty) 'search': search,
      if (role   != null && role.isNotEmpty)   'role':   role,
      if (status != null && status.isNotEmpty) 'status': status,
    });
    return _unwrap(res);
  }

  Future<Map<String, dynamic>> getUser(int id) async {
    final res = await _dio.get('/admin/users/$id');
    return _unwrap(res);
  }

  /// data: { email, password, role, fullName? }
  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    final res = await _dio.post('/admin/users', data: data);
    return _unwrap(res);
  }

  /// data: { fullName?, email?, role? }
  Future<Map<String, dynamic>> updateUser(int id, Map<String, dynamic> data) async {
    final res = await _dio.put('/admin/users/$id', data: data);
    return _unwrap(res);
  }

  Future<void> activateUser(int id) async {
    final res = await _dio.post('/admin/users/$id/activate');
    _unwrap(res);
  }

  Future<void> deactivateUser(int id) async {
    final res = await _dio.post('/admin/users/$id/deactivate');
    _unwrap(res);
  }

  /// data: { newPassword }
  Future<void> resetUserPassword(int id, String newPassword) async {
    final res = await _dio.post('/admin/users/$id/reset-password', data: {
      'newPassword': newPassword,
    });
    _unwrap(res);
  }

  Future<void> deleteUser(int id) async {
    final res = await _dio.delete('/admin/users/$id');
    _unwrap(res);
  }

  Future<void> unlockUser(int id) async {
    final res = await _dio.post('/admin/users/$id/unlock');
    _unwrap(res);
  }

  // ── Audit log (admin) ─────────────────────────────────────────────────────

  // ── Auth (public) ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> register(String email, String password, {String? fullName}) async {
    final res = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      if (fullName != null && fullName.isNotEmpty) 'fullName': fullName,
    });
    return _unwrap(res);
  }

  // ── Settings (admin) ──────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getSettings() async {
    final res = await _dio.get('/admin/settings');
    return _unwrap(res);
  }

  Future<Map<String, dynamic>> updateSettings({
    bool? registrationEnabled,
    bool? emailVerificationEnabled,
  }) async {
    final res = await _dio.put('/admin/settings', data: {
      if (registrationEnabled != null) 'registrationEnabled': registrationEnabled,
      if (emailVerificationEnabled != null) 'emailVerificationEnabled': emailVerificationEnabled,
    });
    return _unwrap(res);
  }

  /// Returns: { items: [...], total, page, pageSize }
  Future<Map<String, dynamic>> getAuditLog({int page = 0, int size = 20, String? eventType}) async {
    final params = <String, dynamic>{'page': page, 'size': size};
    if (eventType != null) params['eventType'] = eventType;
    final res = await _dio.get('/admin/audit-log', queryParameters: params);
    return _unwrap(res);
  }
}
