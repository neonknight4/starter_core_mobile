import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  // Sensitive — keychain/Keystore
  static const _secKeyToken        = 'auth_token';
  static const _secKeyRefreshToken = 'auth_refresh_token';

  // Non-sensitive — SharedPreferences
  static const _keyRole      = 'auth_role';
  static const _keyFullName  = 'auth_full_name';
  static const _keyUserId    = 'auth_user_id';
  static const _keyOnboarded = 'onboarded';

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  String? _token;
  String? _refreshToken;
  String  _role      = 'user';
  String  _fullName  = '';
  int?    _userId;
  bool    _onboarded = false;

  String? get token        => _token;
  String? get refreshToken => _refreshToken;
  String  get role         => _role;
  String  get fullName     => _fullName;
  int?    get userId       => _userId;
  bool    get isLoggedIn   => _token != null;
  bool    get hasOnboarded => _onboarded;

  Future<void> init() async {
    final results = await Future.wait([
      _secure.read(key: _secKeyToken),
      _secure.read(key: _secKeyRefreshToken),
      SharedPreferences.getInstance(),
    ]);
    _token        = results[0] as String?;
    _refreshToken = results[1] as String?;
    final prefs   = results[2] as SharedPreferences;
    _role         = prefs.getString(_keyRole) ?? 'user';
    _fullName     = prefs.getString(_keyFullName) ?? '';
    _userId       = prefs.getInt(_keyUserId);
    _onboarded    = prefs.getBool(_keyOnboarded) ?? false;
  }

  Future<void> saveAuth({
    required String token,
    required String role,
    String? refreshToken,
    String fullName = '',
    int? userId,
  }) async {
    _token        = token;
    _role         = role;
    _refreshToken = refreshToken;
    _fullName     = fullName;
    _userId       = userId;

    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      _secure.write(key: _secKeyToken, value: token),
      if (refreshToken != null)
        _secure.write(key: _secKeyRefreshToken, value: refreshToken),
      prefs.setString(_keyRole, role),
      prefs.setString(_keyFullName, fullName),
      if (userId != null) prefs.setInt(_keyUserId, userId),
    ]);
  }

  Future<void> updateToken(String token) async {
    _token = token;
    await _secure.write(key: _secKeyToken, value: token);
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
    _fullName     = '';
    _userId       = null;

    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      _secure.delete(key: _secKeyToken),
      _secure.delete(key: _secKeyRefreshToken),
      prefs.remove(_keyRole),
      prefs.remove(_keyFullName),
      prefs.remove(_keyUserId),
    ]);
  }
}
