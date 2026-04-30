import 'package:dio/dio.dart';
import 'auth_service.dart';

class ApiService {
  static final ApiService instance = ApiService._();
  ApiService._();

  // TODO: replace with real base URL
  static const _baseUrl = 'http://localhost:8080/api';

  late final Dio _dio;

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
      onError: (error, handler) {
        // 401 → treat as logged out
        if (error.response?.statusCode == 401) {
          AuthService.instance.logout();
        }
        handler.next(error);
      },
    ));
  }

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {}
    await AuthService.instance.logout();
  }

  Future<void> changePassword(String current, String newPass) async {
    await _dio.post('/me/password', data: {
      'currentPassword': current,
      'newPassword': newPass,
    });
  }

  // ── Me ────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getMyProfile() async {
    final res = await _dio.get('/me');
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> updateMyProfile(Map<String, dynamic> data) async {
    final res = await _dio.put('/me', data: data);
    return Map<String, dynamic>.from(res.data as Map);
  }

  // ── Users (admin) ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getUsers({int page = 0, int size = 20, String? search}) async {
    final res = await _dio.get('/users', queryParameters: {
      'page': page,
      'size': size,
      if (search != null && search.isNotEmpty) 'search': search,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> getUser(int id) async {
    final res = await _dio.get('/users/$id');
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    final res = await _dio.post('/users', data: data);
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> updateUser(int id, Map<String, dynamic> data) async {
    final res = await _dio.put('/users/$id', data: data);
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> deleteUser(int id) async {
    await _dio.delete('/users/$id');
  }

  Future<void> resetUserPassword(int id) async {
    await _dio.post('/users/$id/reset-password');
  }

  // ── Audit log (admin) ─────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getAuditLog({int page = 0, int size = 20}) async {
    final res = await _dio.get('/audit-log', queryParameters: {
      'page': page,
      'size': size,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }
}
