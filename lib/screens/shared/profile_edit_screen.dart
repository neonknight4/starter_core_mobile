import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../services/api_service.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _firstName  = TextEditingController();
  final _lastName   = TextEditingController();
  final _email      = TextEditingController();
  final _currentPass = TextEditingController();
  final _newPass     = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _save() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (_firstName.text.isNotEmpty || _lastName.text.isNotEmpty || _email.text.isNotEmpty) {
        await ApiService.instance.updateMyProfile({
          if (_firstName.text.isNotEmpty) 'firstName': _firstName.text.trim(),
          if (_lastName.text.isNotEmpty)  'lastName':  _lastName.text.trim(),
          if (_email.text.isNotEmpty)     'email':     _email.text.trim(),
        });
      }
      if (_currentPass.text.isNotEmpty && _newPass.text.isNotEmpty) {
        await ApiService.instance.changePassword(_currentPass.text, _newPass.text);
      }
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      setState(() {
        _error   = 'Greška pri čuvanju. Pokušaj ponovo.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Uredi profil',
                  style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.4,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close, size: 20, color: c.textTertiary),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                // Avatar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: c.bg1,
                      border: Border.all(color: c.borderSubtle),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(children: [
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(
                          color: c.bg3,
                          border: Border.all(color: c.borderDefault),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            'KO',
                            style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w600, color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.upload_outlined, size: 13),
                              label: const Text('Otpremi sliku', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.textPrimary,
                                side: BorderSide(color: c.borderDefault),
                                minimumSize: const Size(double.infinity, 36),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('PNG/JPG, do 2 MB',
                              style: TextStyle(fontSize: 10, color: c.textTertiary, height: 1.4)),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ),

                _sectionLabel('LIČNI PODACI', c),
                _field('Ime',     _firstName, hint: 'Ime', c: c),
                _field('Prezime', _lastName,  hint: 'Prezime', c: c),
                _field('Email',   _email,     hint: 'email@example.com',
                  type: TextInputType.emailAddress, c: c),

                _sectionLabel('LOZINKA', c),
                _field('Trenutna', _currentPass, hint: '••••••••',
                  obscure: true, c: c),
                _field('Nova', _newPass, hint: 'Najmanje 8 karaktera',
                  obscure: true, c: c),

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha:0.1),
                        border: Border.all(color: AppColors.danger.withValues(alpha:0.3)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(_error!,
                        style: const TextStyle(fontSize: 13, color: AppColors.danger)),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.textPrimary,
                          side: BorderSide(color: c.borderDefault),
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Otkaži'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.textPrimary,
                          foregroundColor: c.bg0,
                          minimumSize: const Size(0, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _loading
                            ? SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: c.bg0),
                              )
                            : const Text('Sačuvaj'),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String label, RoleColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        label,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 10, color: c.textTertiary, letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    required RoleColors c,
    String hint = '',
    TextInputType type = TextInputType.text,
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
          style: TextStyle(fontSize: 12, color: c.textSecondary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 7),
        TextField(
          controller: ctrl,
          keyboardType: type,
          obscureText: obscure,
          decoration: InputDecoration(hintText: hint),
        ),
      ]),
    );
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _currentPass.dispose();
    _newPass.dispose();
    super.dispose();
  }
}
