import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/api_errors.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import 'auth/register_screen.dart';
import 'complete_profile_screen.dart';

class LoginScreen extends StatefulWidget {
  final void Function(String role) onLogin;
  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email    = TextEditingController();
  final _password = TextEditingController();
  late final TapGestureRecognizer _registerRecognizer;
  bool _remember  = true;
  bool _showPass  = false;
  bool _loading   = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _registerRecognizer = TapGestureRecognizer()
      ..onTap = () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RegisterScreen()));
  }

  Future<void> _login() async {
    final email = _email.text.trim();
    final pass  = _password.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Unesi email i lozinku.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final data         = await ApiService.instance.login(email, pass);
      final token        = data['token']        as String;
      final refreshToken = data['refreshToken'] as String?;
      final user         = data['user']         as Map<String, dynamic>;
      final role         = User.normalizeRole(user['role'] as String? ?? '');
      final mustChange   = user['mustChangePassword'] as bool? ?? false;
      final fullName     = user['fullName']     as String? ?? '';
      final userId       = (user['id']          as num?)?.toInt();

      await AuthService.instance.saveAuth(
        token: token, role: role, refreshToken: refreshToken,
        fullName: fullName, userId: userId,
      );

      if (!mounted) return;
      if (mustChange) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => CompleteProfileScreen(
            tempPassword: pass,
            onDone: () => widget.onLogin(role),
          ),
        ));
      } else {
        widget.onLogin(role);
      }
    } catch (e) {
      setState(() { _error = friendlyError(e); _loading = false; });
    }
  }

  Color get _bg           => AppColors.adminBg0;
  Color get _textPrimary  => AppColors.adminTextPrimary;
  Color get _textSecondary=> AppColors.adminTextSecondary;
  Color get _textTertiary => AppColors.adminTextTertiary;
  Color get _accentText   => AppColors.adminAccentText;
  Color get _accent       => AppColors.adminAccent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 32),
            children: [
              _Logo(),
              const SizedBox(height: 40),
              Text(
                'Dobrodošao nazad',
                style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w500,
                  color: _textPrimary, letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Prijavi se da nastaviš.',
                style: TextStyle(fontSize: 14, color: _textSecondary),
              ),
              const SizedBox(height: 32),

              Text('Email adresa',
                style: TextStyle(fontSize: 12, color: _textSecondary, fontWeight: FontWeight.w500)),
              const SizedBox(height: 7),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'ti@example.com'),
              ),
              const SizedBox(height: 14),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Lozinka',
                  style: TextStyle(fontSize: 12, color: _textSecondary, fontWeight: FontWeight.w500)),
                Text('Zaboravljena?',
                  style: TextStyle(fontSize: 12, color: _accentText)),
              ]),
              const SizedBox(height: 7),
              TextField(
                controller: _password,
                obscureText: !_showPass,
                decoration: InputDecoration(
                  hintText: 'Najmanje 8 karaktera',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 18, color: _textTertiary,
                    ),
                    onPressed: () => setState(() => _showPass = !_showPass),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(children: [
                SizedBox(
                  width: 22, height: 22,
                  child: Checkbox(
                    value: _remember,
                    onChanged: (v) => setState(() => _remember = v ?? false),
                    activeColor: _accent,
                  ),
                ),
                const SizedBox(width: 8),
                Text('Zapamti me na ovom uređaju',
                  style: TextStyle(fontSize: 13, color: _textSecondary)),
              ]),
              const SizedBox(height: 16),

              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha:0.1),
                    border: Border.all(color: AppColors.danger.withValues(alpha:0.3)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_error!,
                    style: TextStyle(fontSize: 13, color: AppColors.danger)),
                ),
                const SizedBox(height: 12),
              ],

              ElevatedButton(
                onPressed: _loading ? null : _login,
                child: _loading
                    ? SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _bg,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('Prijavi se'),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
              ),
              const SizedBox(height: 20),

              Row(children: [
                Expanded(child: Divider(color: AppColors.adminBorderSubtle)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'ILI',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11, color: _textTertiary, letterSpacing: 1.2,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: AppColors.adminBorderSubtle)),
              ]),
              const SizedBox(height: 16),

              Center(
                child: Text.rich(TextSpan(
                  style: TextStyle(fontSize: 13, color: _textTertiary),
                  children: [
                    const TextSpan(text: 'Nemaš nalog? '),
                    TextSpan(
                      text: 'Registruj se',
                      style: TextStyle(
                        color: _accentText, fontWeight: FontWeight.w500,
                      ),
                      recognizer: _registerRecognizer,
                    ),
                  ],
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _registerRecognizer.dispose();
    super.dispose();
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const c = AppColors.adminTextPrimary;
    const t = AppColors.adminTextTertiary;
    return Row(children: [
      SizedBox(
        width: 32, height: 32,
        child: Stack(children: [
          Positioned(
            left: 3, top: 3,
            child: Container(
              width: 16, height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: Color.fromRGBO(244, 244, 246, 0.5),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Positioned(
            left: 13, top: 13,
            child: Container(
              width: 16, height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: c,
              ),
            ),
          ),
        ]),
      ),
      const SizedBox(width: 10),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'starter core',
            style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w600,
              color: c, height: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'ADMIN',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 9, color: t, letterSpacing: 1.4, height: 1,
            ),
          ),
        ],
      ),
    ]);
  }
}
