import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../widgets/avatar_widget.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';
import 'profile_edit_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const ProfileScreen({super.key, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.instance.getMyProfile();
      if (mounted) setState(() { _profile = data; _loading = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))),
        );
      }
    }
  }

  String get _fullName  => _profile?['fullName'] as String? ?? '';
  String get _email     => _profile?['email']    as String? ?? '';
  int?   get _userId    => _profile?['id']        as int?;
  bool   get _hasAvatar => _profile?['hasAvatar'] as bool? ?? false;
  bool   get _isAdmin {
    final r = (_profile?['role'] as String? ?? '').toUpperCase();
    return r == 'ADMIN' || r == 'SUPERADMIN';
  }

  String get _initials {
    final parts = _fullName.trim().split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0];
    return '${parts[0][0]}${parts[parts.length - 1][0]}';
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Profil',
                    style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.4,
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      await Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ProfileEditScreen(
                          userId:         _userId,
                          hasAvatar:      _hasAvatar,
                          initialFullName: _fullName,
                          initialEmail:   _email,
                        ),
                      ));
                      _load();
                    },
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: c.bg2,
                        border: Border.all(color: c.borderDefault),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.settings_outlined, size: 15, color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Avatar card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: c.bg1,
                  border: Border.all(color: c.borderSubtle),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Stack(children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [c.accentSoft, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Column(children: [
                    if (_loading)
                      Container(
                        width: 76, height: 76,
                        decoration: BoxDecoration(
                          color: c.bg3,
                          borderRadius: BorderRadius.circular(22),
                        ),
                      )
                    else if (_userId != null)
                      UserAvatar(
                        userId: _userId!,
                        hasAvatar: _hasAvatar,
                        initials: _initials,
                        size: 76,
                        borderRadius: 22,
                        bgColor: c.bg3,
                        textColor: c.textPrimary,
                      )
                    else
                      Container(
                        width: 76, height: 76,
                        decoration: BoxDecoration(
                          color: c.bg3,
                          border: Border.all(color: c.borderDefault),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Center(
                          child: Text(
                            _initials,
                            style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w600, color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Text(
                      _loading ? '...' : (_fullName.isNotEmpty ? _fullName : _email),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _loading ? '' : _email,
                      style: TextStyle(fontSize: 13, color: c.textTertiary),
                    ),
                    if (_isAdmin) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.adminAccentSoft,
                          border: Border.all(color: AppColors.adminAccentBorder),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'ADMIN PRISTUP',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            color: AppColors.adminAccentText,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ]),
                ]),
              ),
            ),
          ),

          // Lični podaci
          _Section(
            title: 'LIČNI PODACI',
            children: [
              _Row(label: 'Ime i prezime', value: _loading ? '...' : (_fullName.isNotEmpty ? _fullName : '—')),
              _Row(label: 'Email', value: _loading ? '...' : (_email.isNotEmpty ? _email : '—'), last: true),
            ],
          ),

          // Sigurnost
          _Section(
            title: 'SIGURNOST',
            children: [
              _Row(label: 'Lozinka', value: 'Promeni', last: true),
            ],
          ),

          // Logout
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: OutlinedButton(
                onPressed: widget.onLogout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger, width: 0.5),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Odjavi se',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ]),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return SliverToBoxAdapter(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text(
            title,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10, color: c.textTertiary, letterSpacing: 1.4,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(
              color: c.bg1,
              border: Border.all(color: c.borderSubtle),
              borderRadius: BorderRadius.circular(14),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Column(children: children),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  final bool last;
  const _Row({required this.label, required this.value, this.last = false});

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: last ? Colors.transparent : c.borderSubtle),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: c.textSecondary)),
          Row(children: [
            Text(value, style: TextStyle(fontSize: 13, color: c.textPrimary)),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, size: 13, color: c.textQuaternary),
          ]),
        ],
      ),
    );
  }
}
