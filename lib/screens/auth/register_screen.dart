import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email    = TextEditingController();
  final _password = TextEditingController();
  final _fullName = TextEditingController();
  bool _showPass  = false;
  bool _loading   = false;
  String? _error;
  bool _done = false;
  bool _requiresVerification = false;

  Color get _bg            => AppColors.adminBg0;
  Color get _textPrimary   => AppColors.adminTextPrimary;
  Color get _textSecondary => AppColors.adminTextSecondary;
  Color get _textTertiary  => AppColors.adminTextTertiary;
  Color get _accent        => AppColors.adminAccent;
  Color get _accentText    => AppColors.adminAccentText;

  Future<void> _register() async {
    final email    = _email.text.trim();
    final password = _password.text;
    final fullName = _fullName.text.trim();
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Unesi email i lozinku.');
      return;
    }
    if (password.length < 8) {
      setState(() => _error = 'Lozinka mora imati najmanje 8 karaktera.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.instance.register(
        email, password, fullName: fullName.isNotEmpty ? fullName : null,
      );
      final requiresVerification = data['requiresVerification'] as bool? ?? false;
      if (mounted) {
        setState(() {
          _loading = false;
          _done = true;
          _requiresVerification = requiresVerification;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = friendlyError(e); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _done ? _buildSuccess() : _buildForm(),
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: AppColors.success, size: 32),
        ),
        const SizedBox(height: 24),
        Text(
          'Nalog kreiran',
          style: TextStyle(
            fontSize: 24, fontWeight: FontWeight.w500,
            color: _textPrimary, letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _requiresVerification
              ? 'Poslatli smo ti email za verifikaciju. Potvrdi adresu pre prijave.'
              : 'Možeš se prijaviti.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: _textSecondary, height: 1.5),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: _accent,
            foregroundColor: _bg,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Prijavi se'),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 32),
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.chevron_left, size: 16, color: _textTertiary),
            Text('Nazad', style: TextStyle(fontSize: 12, color: _textTertiary)),
          ]),
        ),
        const SizedBox(height: 24),
        Text(
          'Registracija',
          style: TextStyle(
            fontSize: 28, fontWeight: FontWeight.w500,
            color: _textPrimary, letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Kreiraj novi nalog.',
          style: TextStyle(fontSize: 14, color: _textSecondary),
        ),
        const SizedBox(height: 32),

        Text('Ime i prezime (opciono)',
          style: TextStyle(fontSize: 12, color: _textSecondary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 7),
        TextField(
          controller: _fullName,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Marko Marković'),
        ),
        const SizedBox(height: 14),

        Text('Email adresa',
          style: TextStyle(fontSize: 12, color: _textSecondary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 7),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'ti@example.com'),
        ),
        const SizedBox(height: 14),

        Text('Lozinka',
          style: TextStyle(fontSize: 12, color: _textSecondary, fontWeight: FontWeight.w500)),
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
        const SizedBox(height: 20),

        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.1),
              border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(_error!,
              style: const TextStyle(fontSize: 13, color: AppColors.danger)),
          ),
          const SizedBox(height: 12),
        ],

        ElevatedButton(
          onPressed: _loading ? null : _register,
          style: ElevatedButton.styleFrom(
            backgroundColor: _accent,
            foregroundColor: _bg,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _loading
              ? SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _bg),
                )
              : const Text('Registruj se'),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text.rich(TextSpan(
            style: TextStyle(fontSize: 13, color: _textTertiary),
            children: [
              const TextSpan(text: 'Već imaš nalog? '),
              TextSpan(
                text: 'Prijavi se',
                style: TextStyle(color: _accentText, fontWeight: FontWeight.w500),
              ),
            ],
          )),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _fullName.dispose();
    super.dispose();
  }
}
