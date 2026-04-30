import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';

class EditUserScreen extends StatefulWidget {
  final User? user;
  final VoidCallback onSaved;

  const EditUserScreen({super.key, this.user, required this.onSaved});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late String _role;
  late bool _active;
  bool _loading = false;
  String? _error;

  bool get _isCreate => widget.user == null;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _firstName = TextEditingController(text: u?.firstName ?? '');
    _lastName  = TextEditingController(text: u?.lastName  ?? '');
    _email     = TextEditingController(text: u?.email     ?? '');
    _role      = u?.role   ?? 'user';
    _active    = u?.status == 'active';
  }

  Future<void> _save() async {
    if (_firstName.text.trim().isEmpty || _email.text.trim().isEmpty) {
      setState(() => _error = 'Ime i email su obavezni.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final data = {
        'firstName': _firstName.text.trim(),
        'lastName':  _lastName.text.trim(),
        'email':     _email.text.trim(),
        'role':      _role,
        'status':    _active ? 'active' : 'inactive',
      };
      if (_isCreate) {
        await ApiService.instance.createUser(data);
      } else {
        await ApiService.instance.updateUser(widget.user!.id, data);
      }
      if (mounted) {
        widget.onSaved();
        Navigator.of(context).pop();
      }
    } on Exception {
      setState(() {
        _error   = 'Greška pri čuvanju. Pokušaj ponovo.';
        _loading = false;
      });
    }
  }

  Future<void> _resetPassword() async {
    await ApiService.instance.resetUserPassword(widget.user!.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reset email poslat.')),
      );
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.adminBg2,
        title: const Text('Obriši korisnika?'),
        content: Text('Trajno briše nalog ${widget.user!.email}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Otkaži')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Obriši', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ApiService.instance.deleteUser(widget.user!.id);
    if (mounted) {
      widget.onSaved();
      Navigator.of(context).pop();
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
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.borderSubtle)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.chevron_left, size: 16, color: c.textTertiary),
                    Text('Korisnici',
                      style: TextStyle(fontSize: 12, color: c.textTertiary)),
                  ]),
                ),
                const SizedBox(height: 10),
                Text(
                  _isCreate ? 'Novi korisnik' : 'Izmena korisnika',
                  style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.4,
                  ),
                ),
                if (!_isCreate) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.adminAccentSoft,
                      border: Border.all(color: AppColors.adminAccentBorder),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'ID · ${widget.user!.id}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: AppColors.adminAccentText,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _sectionHeader('Osnovni podaci'),
                _field('Ime',     _firstName, hint: 'Marko'),
                _field('Prezime', _lastName,  hint: 'Marković'),
                _field('Email',   _email,     hint: 'marko@example.com',
                  type: TextInputType.emailAddress),
                _sectionHeader('Pristup'),
                _rolePicker(c),
                _activeToggle(c),

                if (!_isCreate) ...[
                  _sectionHeader('Opasna zona'),
                  _dangerZone(c),
                ],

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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(0, 46),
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
                            : Text(_isCreate ? 'Kreiraj' : 'Sačuvaj'),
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

  Widget _field(String label, TextEditingController ctrl, {
    String hint = '', TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
          style: TextStyle(
            fontSize: 12,
            color: RoleColorsProvider.of(context).textSecondary,
            fontWeight: FontWeight.w500,
          )),
        const SizedBox(height: 7),
        TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(hintText: hint),
        ),
      ]),
    );
  }

  Widget _rolePicker(RoleColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Uloga',
          style: TextStyle(fontSize: 12, color: c.textSecondary, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(children: [
          for (final r in ['user', 'admin']) ...[
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _role = r),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _role == r ? AppColors.adminAccentSoft : c.bg0,
                    border: Border.all(
                      color: _role == r
                          ? AppColors.adminAccentBorder
                          : c.borderDefault,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        width: 14, height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _role == r
                                ? AppColors.adminAccent
                                : c.borderStrong,
                            width: 1.5,
                          ),
                        ),
                        child: _role == r
                            ? Center(
                                child: Container(
                                  width: 6, height: 6,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.adminAccent,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        r == 'user' ? 'User' : 'Admin',
                        style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        r == 'user' ? 'Standard' : 'Pun pristup',
                        style: TextStyle(fontSize: 11, color: c.textTertiary),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            if (r == 'user') const SizedBox(width: 8),
          ],
        ]),
      ]),
    );
  }

  Widget _activeToggle(RoleColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: c.bg0,
          border: Border.all(color: c.borderSubtle),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Aktivan nalog',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary)),
              const SizedBox(height: 2),
              Text('Neaktivni korisnici se ne mogu prijaviti.',
                style: TextStyle(fontSize: 11, color: c.textTertiary)),
            ]),
          ),
          GestureDetector(
            onTap: () => setState(() => _active = !_active),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36, height: 20,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: _active ? AppColors.adminAccent : c.bg3,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: _active ? AppColors.adminAccentBorder : c.borderDefault,
                ),
              ),
              child: Align(
                alignment: _active ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 14, height: 14,
                  decoration: BoxDecoration(
                    color: c.bg0, shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _dangerZone(RoleColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Container(
        decoration: BoxDecoration(
          color: c.bg1,
          border: Border.all(color: c.borderSubtle),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          _dangerAction(
            title: 'Reset lozinke',
            desc: 'Šalje email sa privremenom lozinkom.',
            label: 'Pošalji reset',
            color: c.textPrimary,
            onTap: _resetPassword,
          ),
          Divider(color: c.borderSubtle, height: 1),
          _dangerAction(
            title: 'Obriši korisnika',
            desc: 'Trajno briše nalog.',
            label: 'Obriši',
            color: AppColors.danger,
            onTap: _delete,
          ),
        ]),
      ),
    );
  }

  Widget _dangerAction({
    required String title,
    required String desc,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final c = RoleColorsProvider.of(context);
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary)),
        const SizedBox(height: 2),
        Text(desc, style: TextStyle(fontSize: 11, color: c.textTertiary)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(
              color: color == AppColors.danger ? AppColors.danger : c.borderDefault,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }

  Widget _sectionHeader(String label) {
    final c = RoleColorsProvider.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.jetBrainsMono(
          fontSize: 10, color: c.textTertiary, letterSpacing: 1.4,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    super.dispose();
  }
}
