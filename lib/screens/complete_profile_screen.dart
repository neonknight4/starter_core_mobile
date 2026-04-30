import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class CompleteProfileScreen extends StatefulWidget {
  final VoidCallback onDone;
  final String tempPassword; // current (temporary) password from login
  const CompleteProfileScreen({
    super.key,
    required this.onDone,
    required this.tempPassword,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _newPass     = TextEditingController();
  final _confirmPass = TextEditingController();
  bool _loading = false;
  String? _error;

  int get _strength {
    final p = _newPass.text;
    int score = 0;
    if (p.length >= 8) score++;
    if (p.contains(RegExp(r'[A-Z]'))) score++;
    if (p.contains(RegExp(r'[0-9]'))) score++;
    if (p.contains(RegExp(r'[!@#\$%^&*]'))) score++;
    return score;
  }

  String get _strengthLabel {
    switch (_strength) {
      case 1: return 'SLABA';
      case 2: return 'SOLIDNA';
      case 3: return 'DOBRA';
      case 4: return 'JAKA';
      default: return '';
    }
  }

  Color get _strengthColor {
    switch (_strength) {
      case 1: return AppColors.danger;
      case 2: return AppColors.warning;
      case 3:
      case 4: return AppColors.userAccent;
      default: return AppColors.adminBg4;
    }
  }

  Future<void> _save() async {
    if (_newPass.text != _confirmPass.text) {
      setState(() => _error = 'Lozinke se ne poklapaju.');
      return;
    }
    if (_strength < 2) {
      setState(() => _error = 'Lozinka je preslab. Dodaj veliko slovo i cifru.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ApiService.instance.updateMyPassword(widget.tempPassword, _newPass.text);
      if (mounted) widget.onDone();
    } on ApiException catch (e) {
      setState(() { _error = e.message; _loading = false; });
      return;
    } on Exception {
      setState(() {
        _error   = 'Greška pri čuvanju. Pokušaj ponovo.';
        _loading = false;
      });
    }
  }

  static const _requirements = [
    'Najmanje 8 karaktera',
    'Veliko slovo',
    'Cifra',
    'Specijalan karakter',
  ];

  bool _reqMet(int i) {
    final p = _newPass.text;
    switch (i) {
      case 0: return p.length >= 8;
      case 1: return p.contains(RegExp(r'[A-Z]'));
      case 2: return p.contains(RegExp(r'[0-9]'));
      case 3: return p.contains(RegExp(r'[!@#\$%^&*]'));
      default: return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.userBg0,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: AppColors.userAccentSoft,
                border: Border.all(color: AppColors.userAccentBorder),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.lock_outline, color: AppColors.userAccentText, size: 20),
            ),
            const SizedBox(height: 18),
            const Text(
              'Postavi novu lozinku',
              style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w500,
                letterSpacing: -0.4, color: AppColors.userTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pre prvog prijavljivanja moraš da promeniš privremenu lozinku.',
              style: TextStyle(
                fontSize: 13, color: AppColors.userTextSecondary, height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // New password
            const Text('Nova lozinka',
              style: TextStyle(fontSize: 12, color: AppColors.userTextSecondary, fontWeight: FontWeight.w500)),
            const SizedBox(height: 7),
            TextField(
              controller: _newPass,
              obscureText: true,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'Najmanje 8 karaktera'),
              style: const TextStyle(color: AppColors.userTextPrimary),
            ),
            if (_newPass.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(children: List.generate(4, (i) => Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: i < _strength ? _strengthColor : AppColors.userBg3,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ))),
              const SizedBox(height: 6),
              Text(
                _strengthLabel,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11, color: _strengthColor, letterSpacing: 0.4,
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Confirm password
            const Text('Potvrdi lozinku',
              style: TextStyle(fontSize: 12, color: AppColors.userTextSecondary, fontWeight: FontWeight.w500)),
            const SizedBox(height: 7),
            TextField(
              controller: _confirmPass,
              obscureText: true,
              decoration: const InputDecoration(hintText: '••••••••'),
              style: const TextStyle(color: AppColors.userTextPrimary),
            ),
            const SizedBox(height: 14),

            // Requirements
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.userBg1,
                border: Border.all(color: AppColors.userBorderSubtle),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ZAHTEVI',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9, color: AppColors.userTextTertiary, letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(_requirements.length, (i) => Padding(
                    padding: EdgeInsets.only(bottom: i < _requirements.length - 1 ? 6 : 0),
                    child: Row(children: [
                      _reqMet(i)
                          ? const Icon(Icons.check, size: 13, color: AppColors.success)
                          : Container(
                              width: 13, height: 13,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.userTextQuaternary, width: 1.5),
                              ),
                            ),
                      const SizedBox(width: 8),
                      Text(
                        _requirements[i],
                        style: TextStyle(
                          fontSize: 12,
                          color: _reqMet(i)
                              ? AppColors.userTextSecondary
                              : AppColors.userTextTertiary,
                        ),
                      ),
                    ]),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 8),

            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha:0.1),
                  border: Border.all(color: AppColors.danger.withValues(alpha:0.3)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_error!,
                  style: const TextStyle(fontSize: 13, color: AppColors.danger)),
              ),
              const SizedBox(height: 12),
            ],

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userTextPrimary,
                  foregroundColor: AppColors.userBg0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.userBg0,
                        ),
                      )
                    : const Text('Sačuvaj i nastavi',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _newPass.dispose();
    _confirmPass.dispose();
    super.dispose();
  }
}
