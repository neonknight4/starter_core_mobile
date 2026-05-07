import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../widgets/avatar_widget.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';
import 'edit_user_screen.dart';

class UserDetailScreen extends StatefulWidget {
  final User user;
  final VoidCallback onChanged;

  const UserDetailScreen({super.key, required this.user, required this.onChanged});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late User _user;
  bool _actionLoading = false;

  static final _statusLabel = {
    'active':    'Aktivan',
    'invited':   'Pozvan',
    'suspended': 'Suspendovan',
    'locked':    'Zaključan',
  };

  static final _statusColor = {
    'active':    AppColors.success,
    'invited':   AppColors.warning,
    'suspended': AppColors.danger,
    'locked':    AppColors.warning,
  };

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _reload() async {
    try {
      final data = await ApiService.instance.getUser(_user.id);
      if (mounted) setState(() => _user = User.fromJson(data));
    } catch (_) {}
  }

  Future<void> _openEdit() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditUserScreen(
          user: _user,
          onSaved: widget.onChanged,
        ),
      ),
    );
    await _reload();
  }

  Future<void> _toggleActive() async {
    setState(() => _actionLoading = true);
    try {
      if (_user.active) {
        await ApiService.instance.deactivateUser(_user.id);
      } else {
        await ApiService.instance.activateUser(_user.id);
      }
      widget.onChanged();
      await _reload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _unlock() async {
    setState(() => _actionLoading = true);
    try {
      await ApiService.instance.unlockUser(_user.id);
      widget.onChanged();
      await _reload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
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
      await ApiService.instance.resetUserPassword(_user.id, newPass);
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

  Future<void> _deleteUser() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.adminBg2,
        title: const Text('Obriši korisnika', style: TextStyle(fontSize: 16)),
        content: Text(
          'Ovo briše korisnika "${_user.email}" trajno. Nastavi?',
          style: const TextStyle(fontSize: 13),
        ),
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
      await ApiService.instance.deleteUser(_user.id);
      if (mounted) {
        widget.onChanged();
        Navigator.of(context).pop();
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
    final status      = _user.status;
    final statusLabel = _statusLabel[status] ?? status;
    final statusColor = _statusColor[status] ?? c.textTertiary;

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: Column(children: [
          // Header bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.borderSubtle)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.chevron_left, size: 16, color: c.textTertiary),
                  Text('Korisnici', style: TextStyle(fontSize: 12, color: c.textTertiary)),
                ]),
              ),
              const SizedBox(height: 10),
              const Text(
                'Detalji korisnika',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.4),
              ),
            ]),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [

                // Avatar + name + email
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: Row(children: [
                    UserAvatar(
                      userId: _user.id,
                      hasAvatar: _user.hasAvatar,
                      initials: _user.initials,
                      size: 60,
                      borderRadius: 16,
                      bgColor: c.bg3,
                      textColor: c.textSecondary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          _user.fullName.isNotEmpty ? _user.fullName : '—',
                          style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600, color: c.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _user.email,
                          style: TextStyle(fontSize: 13, color: c.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(children: [
                          // Role badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.adminAccentSoft,
                              border: Border.all(color: AppColors.adminAccentBorder),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              _user.role,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 9,
                                color: _user.role == 'superadmin'
                                    ? AppColors.superadminAccentText
                                    : AppColors.adminAccentText,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Status badge
                          Row(children: [
                            Container(
                              width: 5, height: 5,
                              decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              statusLabel,
                              style: TextStyle(fontSize: 11, color: c.textTertiary),
                            ),
                          ]),
                        ]),
                      ]),
                    ),
                  ]),
                ),

                // ID chip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: c.bg2,
                      border: Border.all(color: c.borderSubtle),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('ID', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: c.textTertiary)),
                      const SizedBox(width: 8),
                      Text(
                        _user.id.toString(),
                        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: c.textSecondary),
                      ),
                    ]),
                  ),
                ),

                // Izmeni button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: ElevatedButton.icon(
                    onPressed: _openEdit,
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Izmeni korisnika'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.textPrimary,
                      foregroundColor: c.bg0,
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

                // Activate / deactivate
                _sectionLabel('Status naloga', c),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.bg1,
                      border: Border.all(color: c.borderSubtle),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            _user.active ? 'Nalog je aktivan' : 'Nalog je suspendovan',
                            style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _user.active
                                ? 'Korisnik se može prijaviti u sistem.'
                                : 'Korisnik ne može da se prijavi.',
                            style: TextStyle(fontSize: 11, color: c.textTertiary),
                          ),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      _actionLoading
                          ? SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: c.accent),
                            )
                          : OutlinedButton(
                              onPressed: _toggleActive,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _user.active ? AppColors.danger : AppColors.success,
                                side: BorderSide(
                                  color: _user.active
                                      ? AppColors.danger.withValues(alpha: 0.4)
                                      : AppColors.success.withValues(alpha: 0.4),
                                ),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                minimumSize: const Size(0, 32),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              child: Text(
                                _user.active ? 'Deaktiviraj' : 'Aktiviraj',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                    ]),
                  ),
                ),

                // Unlock row (shown only when locked)
                if (_user.locked) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.08),
                        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(
                              'Nalog je privremeno zaključan',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Previše neuspelih pokušaja prijave.',
                              style: TextStyle(fontSize: 11, color: c.textTertiary),
                            ),
                          ]),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: _actionLoading ? null : _unlock,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.warning,
                            side: BorderSide(color: AppColors.warning.withValues(alpha: 0.5)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            minimumSize: const Size(0, 32),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Otključaj', style: TextStyle(fontSize: 12)),
                        ),
                      ]),
                    ),
                  ),
                ],

                // Danger zone
                _sectionLabel('Opasna zona', c),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: c.bg1,
                      border: Border.all(color: c.borderSubtle),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(children: [
                      _dangerRow(
                        title: 'Reset lozinke',
                        desc: 'Admin postavlja novu lozinku korisniku.',
                        label: 'Resetuj',
                        color: c.textPrimary,
                        borderColor: c.borderDefault,
                        onTap: _resetPassword,
                        c: c,
                        last: false,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Divider(color: c.borderSubtle, height: 1),
                      ),
                      _dangerRow(
                        title: 'Obriši korisnika',
                        desc: 'Trajno uklanja nalog iz sistema.',
                        label: 'Obriši',
                        color: AppColors.danger,
                        borderColor: c.borderDefault,
                        onTap: _deleteUser,
                        c: c,
                        last: true,
                      ),
                    ]),
                  ),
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
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: c.textTertiary, letterSpacing: 1.4),
      ),
    );
  }

  Widget _dangerRow({
    required String title,
    required String desc,
    required String label,
    required Color color,
    required Color borderColor,
    required VoidCallback onTap,
    required RoleColors c,
    required bool last,
  }) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary)),
        const SizedBox(height: 2),
        Text(desc, style: TextStyle(fontSize: 11, color: c.textTertiary)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: borderColor),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}
