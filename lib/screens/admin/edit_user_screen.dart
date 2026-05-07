import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';
import '../../services/auth_service.dart';

class EditUserScreen extends StatefulWidget {
  final User? user;
  final VoidCallback onSaved;

  const EditUserScreen({super.key, this.user, required this.onSaved});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  late final TextEditingController _fullName;
  late final TextEditingController _email;
  late final TextEditingController _password; // only on create
  late String _role;
  late bool _active;
  bool _loading = false;
  String? _error;

  bool get _isCreate => widget.user == null;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _fullName = TextEditingController(text: u?.fullName ?? '');
    _email    = TextEditingController(text: u?.email    ?? '');
    _password = TextEditingController();
    _role     = u?.role ?? 'user';
    _active   = u?.active ?? true;
  }

  Future<void> _save() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Email je obavezan.');
      return;
    }
    if (_isCreate && _password.text.isEmpty) {
      setState(() => _error = 'Lozinka je obavezna za novog korisnika.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      if (_isCreate) {
        await ApiService.instance.createUser({
          'email':    _email.text.trim(),
          'password': _password.text,
          'role':     User.toApiRole(_role),
          if (_fullName.text.trim().isNotEmpty) 'fullName': _fullName.text.trim(),
        });
      } else {
        await ApiService.instance.updateUser(widget.user!.id, {
          if (_fullName.text.trim().isNotEmpty) 'fullName': _fullName.text.trim(),
          'email': _email.text.trim(),
          'role':  User.toApiRole(_role),
        });
        // Activate/deactivate if changed
        if (_active != widget.user!.active) {
          if (_active) {
            await ApiService.instance.activateUser(widget.user!.id);
          } else {
            await ApiService.instance.deactivateUser(widget.user!.id);
          }
        }
      }
      if (mounted) {
        widget.onSaved();
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() { _error = friendlyError(e); _loading = false; });
    }
  }

  Future<void> _deleteUser() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.adminBg2,
        title: const Text('Obriši korisnika', style: TextStyle(fontSize: 16)),
        content: Text('Ovo briše korisnika "${widget.user!.email}" trajno. Nastavi?',
          style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Otkaži')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Obriši'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ApiService.instance.deleteUser(widget.user!.id);
      if (mounted) {
        widget.onSaved();
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e))));
      }
    }
  }

  Future<void> _resetPassword() async {
    final ctrl = TextEditingController();
    final newPass = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.adminBg2,
        title: const Text('Nova lozinka', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Unesi novu lozinku'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Otkaži')),
          TextButton(
            onPressed: () => Navigator.pop(context, ctrl.text),
            child: const Text('Pošalji'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (newPass == null || newPass.isEmpty) return;
    try {
      await ApiService.instance.resetUserPassword(widget.user!.id, newPass);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lozinka resetovana.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e))));
      }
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
                    Text('Korisnici', style: TextStyle(fontSize: 12, color: c.textTertiary)),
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
                        fontSize: 10, color: AppColors.adminAccentText, letterSpacing: 0.6,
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
                _sectionLabel('Osnovni podaci', c),
                _field('Ime i prezime', _fullName, hint: 'Marko Marković', c: c),
                _field('Email', _email, hint: 'marko@example.com',
                  type: TextInputType.emailAddress, c: c),
                if (_isCreate)
                  _field('Lozinka', _password, hint: 'Privremena lozinka',
                    obscure: true, c: c),

                _sectionLabel('Pristup', c),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Uloga',
                      style: TextStyle(fontSize: 12, color: c.textSecondary, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    _RolePicker(
                      selected: _role,
                      onChanged: (r) => setState(() => _role = r),
                      isSuperadmin: AuthService.instance.role == 'superadmin',
                      c: c,
                    ),
                  ]),
                ),
                if (!_isCreate) _activeToggle(c),

                if (!_isCreate) ...[
                  _sectionLabel('Opasna zona', c),
                  _dangerZone(c),
                ],

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _loading
                            ? SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: c.bg0),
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

  Widget _sectionLabel(String label, RoleColors c) {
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
                  decoration: BoxDecoration(color: c.bg0, shape: BoxShape.circle),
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
            desc: 'Admin postavlja novu lozinku korisniku.',
            label: 'Resetuj',
            color: c.textPrimary,
            onTap: _resetPassword,
            c: c,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Divider(color: c.borderSubtle, height: 1),
          ),
          _dangerAction(
            title: 'Obriši korisnika',
            desc: 'Trajno uklanja nalog iz sistema.',
            label: 'Obriši',
            color: AppColors.danger,
            onTap: _deleteUser,
            c: c,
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
    required RoleColors c,
  }) {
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
            side: BorderSide(color: c.borderDefault),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }
}

class _RolePicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final bool isSuperadmin;
  final RoleColors c;

  const _RolePicker({
    required this.selected,
    required this.onChanged,
    required this.isSuperadmin,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final roles = isSuperadmin
        ? ['user', 'admin', 'superadmin']
        : ['user', 'admin'];
    final labels = {'user': 'User', 'admin': 'Admin', 'superadmin': 'Superadmin'};
    final descs  = {'user': 'Standard', 'admin': 'Pun pristup', 'superadmin': 'Sve ovlašćenje'};

    return Wrap(
      spacing: 8, runSpacing: 8,
      children: roles.map((r) {
        final isSelected = selected == r;
        final accent = r == 'superadmin' ? AppColors.superadminAccent : AppColors.adminAccent;
        final accentSoft = r == 'superadmin' ? AppColors.superadminAccentSoft : AppColors.adminAccentSoft;
        final accentBorder = r == 'superadmin' ? AppColors.superadminAccentBorder : AppColors.adminAccentBorder;
        return GestureDetector(
          onTap: () => onChanged(r),
          child: Container(
            width: isSuperadmin ? null : double.infinity,
            constraints: isSuperadmin ? const BoxConstraints(minWidth: 80) : null,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? accentSoft : c.bg0,
              border: Border.all(color: isSelected ? accentBorder : c.borderDefault),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 14, height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? accent : c.borderStrong,
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? Center(child: Container(
                          width: 6, height: 6,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
                        ))
                      : null,
                ),
                const SizedBox(width: 8),
                Text(
                  labels[r]!,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary),
                ),
              ]),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.only(left: 22),
                child: Text(descs[r]!, style: TextStyle(fontSize: 11, color: c.textTertiary)),
              ),
            ]),
          ),
        );
      }).toList(),
    );
  }
}
