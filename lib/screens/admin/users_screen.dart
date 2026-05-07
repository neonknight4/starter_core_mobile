import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../widgets/common.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';
import '../../widgets/avatar_widget.dart';
import 'edit_user_screen.dart';
import 'user_detail_screen.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<User> _users = [];
  int _total = 0, _active = 0, _invited = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _page = 0;
  String _search = '';
  String? _filterRole;   // null=all, 'REGULAR_USER', 'ADMIN', 'SUPERADMIN'
  String? _filterStatus; // null=all, 'active', 'invited', 'suspended'
  String? _error;
  Timer? _debounce;

  static const _pageSize = 20;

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

  Future<void> _load({bool spinner = true}) async {
    if (spinner) setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.instance.getUsers(
        search: _search.isEmpty ? null : _search,
        role:   _filterRole,
        status: _filterStatus,
        page:   0,
        size:   _pageSize,
      );
      final items = (data['items'] as List? ?? [])
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
      final total = data['total'] as int? ?? items.length;
      if (mounted) {
        setState(() {
          _users   = items;
          _page    = 0;
          _hasMore = items.length < total;
          _total   = total;
          _active  = items.where((u) => u.active && !u.mustChangePassword).length;
          _invited = items.where((u) => u.mustChangePassword).length;
          _loading = false;
          _error   = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = friendlyError(e);
        });
      }
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final data = await ApiService.instance.getUsers(
        search: _search.isEmpty ? null : _search,
        role:   _filterRole,
        status: _filterStatus,
        page:   _page + 1,
        size:   _pageSize,
      );
      final items = (data['items'] as List? ?? [])
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
      final total = data['total'] as int? ?? (_users.length + items.length);
      if (mounted) {
        setState(() {
          _users.addAll(items);
          _page   += 1;
          _hasMore = _users.length < total;
          _active  = _users.where((u) => u.active && !u.mustChangePassword).length;
          _invited = _users.where((u) => u.mustChangePassword).length;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _setFilter({String? role, String? status}) {
    setState(() {
      _filterRole   = role;
      _filterStatus = status;
    });
    _load();
  }

  void _openCreate() => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => EditUserScreen(onSaved: _load)),
  );

  void _openDetail(User u) => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => UserDetailScreen(user: u, onChanged: _load)),
  );

  Widget _chip(String label, bool selected, VoidCallback onTap, RoleColors c) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? c.accentSoft : c.bg2,
          border: Border.all(color: selected ? c.accentBorder : c.borderSubtle),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? c.accentText : c.textTertiary,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: Stack(children: [
          RefreshIndicator(
            onRefresh: () => _load(spinner: false),
            color: c.accent,
            backgroundColor: c.bg2,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Header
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
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: TextField(
                      onChanged: (v) {
                        _search = v;
                        _debounce?.cancel();
                        _debounce = Timer(const Duration(milliseconds: 400), _load);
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

                // Role filter chips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        _chip('Sve uloge', _filterRole == null, () {
                          if (_filterRole != null) _setFilter(role: null, status: _filterStatus);
                        }, c),
                        _chip('User', _filterRole == 'REGULAR_USER', () {
                          _setFilter(
                            role: _filterRole == 'REGULAR_USER' ? null : 'REGULAR_USER',
                            status: _filterStatus,
                          );
                        }, c),
                        _chip('Admin', _filterRole == 'ADMIN', () {
                          _setFilter(
                            role: _filterRole == 'ADMIN' ? null : 'ADMIN',
                            status: _filterStatus,
                          );
                        }, c),
                        _chip('Superadmin', _filterRole == 'SUPERADMIN', () {
                          _setFilter(
                            role: _filterRole == 'SUPERADMIN' ? null : 'SUPERADMIN',
                            status: _filterStatus,
                          );
                        }, c),
                      ]),
                    ),
                  ),
                ),

                // Status filter chips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        _chip('Svi statusi', _filterStatus == null, () {
                          if (_filterStatus != null) _setFilter(role: _filterRole, status: null);
                        }, c),
                        _chip('Aktivni', _filterStatus == 'active', () {
                          _setFilter(
                            role: _filterRole,
                            status: _filterStatus == 'active' ? null : 'active',
                          );
                        }, c),
                        _chip('Pozvani', _filterStatus == 'invited', () {
                          _setFilter(
                            role: _filterRole,
                            status: _filterStatus == 'invited' ? null : 'invited',
                          );
                        }, c),
                        _chip('Suspendovani', _filterStatus == 'suspended', () {
                          _setFilter(
                            role: _filterRole,
                            status: _filterStatus == 'suspended' ? null : 'suspended',
                          );
                        }, c),
                      ]),
                    ),
                  ),
                ),

                // Error banner
                if (_error != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withValues(alpha: 0.1),
                          border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(children: [
                          Icon(Icons.error_outline, size: 14, color: AppColors.danger),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_error!,
                              style: const TextStyle(fontSize: 12, color: AppColors.danger)),
                          ),
                          GestureDetector(
                            onTap: _load,
                            child: Text('Pokušaj ponovo',
                              style: TextStyle(
                                fontSize: 11, color: AppColors.danger,
                                decoration: TextDecoration.underline,
                              )),
                          ),
                        ]),
                      ),
                    ),
                  ),

                // List
                if (_loading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_users.isEmpty && _error == null)
                  SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.people_outline,
                      title: 'Nema korisnika',
                      description: _filterRole != null || _filterStatus != null
                          ? 'Nema korisnika za izabrane filtere.'
                          : 'Dodaj prvog korisnika klikom na + dugme.',
                    ),
                  )
                else if (_users.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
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
                                onTap: () => _openDetail(u),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Load more
                if (_hasMore || _loadingMore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: _loadingMore
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: c.accent),
                                ),
                              ),
                            )
                          : OutlinedButton(
                              onPressed: _loadMore,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: c.textSecondary,
                                side: BorderSide(color: c.borderDefault),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                minimumSize: const Size(double.infinity, 40),
                              ),
                              child: Text(
                                'Učitaj više',
                                style: TextStyle(fontSize: 13, color: c.textSecondary),
                              ),
                            ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),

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
          UserAvatar(
            userId: user.id,
            hasAvatar: user.hasAvatar,
            initials: user.initials,
            size: 38,
            borderRadius: 10,
            bgColor: c.bg3,
            textColor: c.textSecondary,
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
                        user.role == 'superadmin' ? 'superadmin' : 'admin',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 9,
                          color: user.role == 'superadmin'
                              ? AppColors.superadminAccentText
                              : AppColors.adminAccentText,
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
