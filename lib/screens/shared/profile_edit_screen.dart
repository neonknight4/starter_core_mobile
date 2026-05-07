import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../widgets/avatar_widget.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';

class ProfileEditScreen extends StatefulWidget {
  final int?   userId;
  final bool   hasAvatar;
  final String initialFullName;
  final String initialEmail;

  const ProfileEditScreen({
    super.key,
    this.userId,
    this.hasAvatar      = false,
    this.initialFullName = '',
    this.initialEmail    = '',
  });

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late final TextEditingController _fullName;
  late final TextEditingController _email;
  final _currentPass = TextEditingController();
  final _newPass     = TextEditingController();
  bool _loading    = false;
  bool _uploading  = false;
  bool _deleting   = false;
  bool _hasAvatar  = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fullName   = TextEditingController(text: widget.initialFullName);
    _email      = TextEditingController(text: widget.initialEmail);
    _hasAvatar  = widget.hasAvatar;
  }

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 512,
    );
    if (xfile == null) return;
    setState(() => _uploading = true);
    try {
      await ApiService.instance.uploadAvatar(xfile.path);
      if (widget.userId != null) await UserAvatar.invalidate(widget.userId!);
      if (mounted) setState(() { _uploading = false; _hasAvatar = true; });
    } catch (e) {
      if (mounted) {
        setState(() => _uploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))),
        );
      }
    }
  }

  Future<void> _deleteAvatar() async {
    setState(() => _deleting = true);
    try {
      await ApiService.instance.deleteAvatar();
      if (widget.userId != null) await UserAvatar.invalidate(widget.userId!);
      if (mounted) setState(() { _deleting = false; _hasAvatar = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))),
        );
      }
    }
  }

  Future<void> _save() async {
    setState(() { _loading = true; _error = null; });
    try {
      final newName  = _fullName.text.trim();
      final newEmail = _email.text.trim();
      if (newName.isNotEmpty && newName != widget.initialFullName) {
        await ApiService.instance.updateMyFullName(newName);
      }
      if (newEmail.isNotEmpty && newEmail != widget.initialEmail) {
        await ApiService.instance.updateMyEmail(newEmail);
      }
      if (_currentPass.text.isNotEmpty && _newPass.text.isNotEmpty) {
        await ApiService.instance.updateMyPassword(_currentPass.text, _newPass.text);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() { _error = friendlyError(e); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: Column(children: [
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
                      if (widget.userId != null)
                        UserAvatar(
                          key: ValueKey(_hasAvatar),
                          userId: widget.userId!,
                          hasAvatar: _hasAvatar,
                          initials: _initials,
                          size: 72,
                          borderRadius: 18,
                          bgColor: c.bg3,
                          textColor: c.textPrimary,
                        )
                      else
                        Container(
                          width: 72, height: 72,
                          decoration: BoxDecoration(
                            color: c.bg3,
                            border: Border.all(color: c.borderDefault),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Center(
                            child: Text(
                              _initials,
                              style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w600,
                                color: c.textPrimary,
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
                              onPressed: _uploading ? null : _pickAndUpload,
                              icon: _uploading
                                  ? SizedBox(
                                      width: 13, height: 13,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5, color: c.textPrimary,
                                      ),
                                    )
                                  : const Icon(Icons.upload_outlined, size: 13),
                              label: Text(
                                _uploading ? 'Otpremam...' : 'Otpremi sliku',
                                style: const TextStyle(fontSize: 12),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.textPrimary,
                                side: BorderSide(color: c.borderDefault),
                                minimumSize: const Size(double.infinity, 36),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            if (_hasAvatar) ...[
                              const SizedBox(height: 6),
                              OutlinedButton.icon(
                                onPressed: _deleting ? null : _deleteAvatar,
                                icon: _deleting
                                    ? SizedBox(
                                        width: 13, height: 13,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1.5, color: AppColors.danger,
                                        ),
                                      )
                                    : const Icon(Icons.delete_outline, size: 13),
                                label: Text(
                                  _deleting ? 'Brišem...' : 'Ukloni sliku',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                  side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
                                  minimumSize: const Size(double.infinity, 36),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Text('PNG/JPG, do 2 MB',
                              style: TextStyle(
                                fontSize: 10, color: c.textTertiary, height: 1.4,
                              )),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ),

                _sectionLabel('LIČNI PODACI', c),
                _field('Ime i prezime', _fullName, hint: 'Marko Marković', c: c),
                _field('Email', _email, hint: 'email@example.com',
                  type: TextInputType.emailAddress, c: c),

                _sectionLabel('LOZINKA', c),
                _field('Trenutna lozinka', _currentPass, hint: '••••••••',
                  obscure: true, c: c),
                _field('Nova lozinka', _newPass, hint: 'Najmanje 8 karaktera',
                  obscure: true, c: c),

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.1),
                        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _loading
                            ? SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2, color: c.bg0,
                                ),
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

  String get _initials {
    final name = _fullName.text.trim();
    final parts = name.split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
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
          style: TextStyle(
            fontSize: 12, color: c.textSecondary, fontWeight: FontWeight.w500,
          )),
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
    _fullName.dispose();
    _email.dispose();
    _currentPass.dispose();
    _newPass.dispose();
    super.dispose();
  }
}
