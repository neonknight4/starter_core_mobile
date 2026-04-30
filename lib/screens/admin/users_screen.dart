import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../widgets/common.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import 'edit_user_screen.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<User> _users = [];
  int _total = 0, _active = 0, _invited = 0;
  bool _loading = true;
  String _search = '';

  static final _statusLabel = {
    'active':    'Aktivan',
    'invited':   'Pozvan',
    'suspended': 'Suspendovan',
  };

  static final _statusColor = {
    'active':    AppColors.success,
    'invited':   AppColors.warning,
    'suspended': AppColors.danger,
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.instance.getUsers(search: _search.isEmpty ? null : _search);
      final items = (data['items'] as List? ?? [])
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        _users   = items;
        _total   = data['total'] as int? ?? items.length;
        _active  = items.where((u) => u.active && !u.mustChangePassword).length;
        _invited = items.where((u) => u.mustChangePassword).length;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  void _openCreate() => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => EditUserScreen(onSaved: _load)),
  );

  void _openEdit(User u) => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => EditUserScreen(user: u, onSaved: _load)),
  );

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: Stack(children: [
          CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Korisnici',
                          style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w500,
                            letterSpacing: -0.4,
                          ),
                        ),
                        GestureDetector(
                          onTap: _openCreate,
                          child: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: c.bg2,
                              border: Border.all(color: c.borderDefault),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.add, size: 16, color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Upravljaj nalozima i pristupom',
                      style: TextStyle(fontSize: 13, color: c.textTertiary)),
                  ],
                ),
              ),
            ),

            // Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Row(children: [
                  Expanded(child: StatCard(
                    label: 'Ukupno',
                    value: _total.toString(),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: StatCard(
                    label: 'Aktivni',
                    value: _active.toString(),
                    dot: AppColors.success,
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: StatCard(
                    label: 'Pozvani',
                    value: _invited.toString(),
                    dot: AppColors.warning,
                  )),
                ]),
              ),
            ),

            // Search
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: TextField(
                  onChanged: (v) {
                    _search = v;
                    _load();
                  },
                  decoration: InputDecoration(
                    hintText: 'Pretraži korisnike...',
                    prefixIcon: Icon(Icons.search, size: 16, color: c.textTertiary),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  style: TextStyle(fontSize: 13, color: c.textPrimary),
                ),
              ),
            ),

            // List
            if (_loading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_users.isEmpty)
              SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.people_outline,
                  title: 'Nema korisnika',
                  description: 'Dodaj prvog korisnika klikom na + dugme.',
                ),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  child: Container(
                    decoration: BoxDecoration(
                      color: c.bg1,
                      border: Border.all(color: c.borderSubtle),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Column(
                        children: List.generate(_users.length, (i) {
                          final u = _users[i];
                          return _UserRow(
                            user: u,
                            last: i == _users.length - 1,
                            statusLabel: _statusLabel[u.status] ?? u.status,
                            statusColor: _statusColor[u.status] ?? c.textTertiary,
                            onTap: () => _openEdit(u),
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
          ]),

          // FAB
          Positioned(
            right: 20, bottom: 20,
            child: GestureDetector(
              onTap: _openCreate,
              child: Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: c.textPrimary,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8)),
                  ],
                ),
                child: Icon(Icons.add, size: 22, color: c.bg0),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  final User user;
  final bool last;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onTap;

  const _UserRow({
    required this.user,
    required this.last,
    required this.statusLabel,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: last ? Colors.transparent : c.borderSubtle),
          ),
        ),
        child: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: c.bg3,
              border: Border.all(color: c.borderSubtle),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                user.initials,
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(
                    child: Text(
                      user.fullName,
                      style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500, color: c.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (user.isAdmin) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.adminAccentSoft,
                        border: Border.all(color: AppColors.adminAccentBorder),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'admin',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 9,
                          color: AppColors.adminAccentText,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 3),
                Row(children: [
                  Container(
                    width: 5, height: 5,
                    decoration: BoxDecoration(
                      color: statusColor, shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(statusLabel,
                    style: TextStyle(fontSize: 11, color: c.textTertiary)),
                  const SizedBox(width: 6),
                  Text('·', style: TextStyle(color: c.textQuaternary, fontSize: 11)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      user.email,
                      style: TextStyle(fontSize: 11, color: c.textTertiary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, size: 14, color: c.textQuaternary),
        ]),
      ),
    );
  }
}
