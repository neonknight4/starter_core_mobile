import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  static const _keyToken        = 'auth_token';
  static const _keyRefreshToken = 'auth_refresh_token';
  static const _keyRole         = 'auth_role';
  static const _keyOnboarded    = 'onboarded';

  String? _token;
  String? _refreshToken;
  String  _role      = 'user';
  bool    _onboarded = false;

  String? get token        => _token;
  String? get refreshToken => _refreshToken;
  String  get role         => _role;
  bool    get isLoggedIn   => _token != null;
  bool    get hasOnboarded => _onboarded;

  Future<void> init() async {
    final prefs  = await SharedPreferences.getInstance();
    _token        = prefs.getString(_keyToken);
    _refreshToken = prefs.getString(_keyRefreshToken);
    _role         = prefs.getString(_keyRole) ?? 'user';
    _onboarded    = prefs.getBool(_keyOnboarded) ?? false;
  }

  Future<void> saveAuth({
    required String token,
    required String role,
    String? refreshToken,
  }) async {
    _token        = token;
    _role         = role;
    _refreshToken = refreshToken;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyRole, role);
    if (refreshToken != null) {
      await prefs.setString(_keyRefreshToken, refreshToken);
    }
  }

  Future<void> updateToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  Future<void> completeOnboarding() async {
    _onboarded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboarded, true);
  }

  Future<void> logout() async {
    _token        = null;
    _refreshToken = null;
    _role         = 'user';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyRefreshToken);
    await prefs.remove(_keyRole);
  }
}
