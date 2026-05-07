import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../widgets/common.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  List<Map<String, dynamic>> _rows = [];
  int _total = 0, _page = 0;
  bool _loading = true;
  String? _filterEvent;
  String? _error;

  static const _pageSize = 20;

  static const _eventLabel = {
    'LOGIN_SUCCESS':    'login.success',
    'LOGIN_FAILURE':    'login.failure',
    'LOGOUT':           'logout',
    'USER_CREATED':     'user.created',
    'USER_UPDATED':     'user.updated',
    'USER_DELETED':     'user.deleted',
    'USER_ACTIVATED':   'user.activated',
    'USER_DEACTIVATED': 'user.deactivated',
    'PASSWORD_RESET':   'password.reset',
    'AVATAR_UPDATED':   'avatar.updated',
  };

  static const _filterOptions = [
    ('LOGIN_SUCCESS',    'Login OK'),
    ('LOGIN_FAILURE',    'Login fail'),
    ('LOGOUT',           'Logout'),
    ('USER_CREATED',     'Kreiran'),
    ('USER_UPDATED',     'Izmenjen'),
    ('USER_DELETED',     'Obrisan'),
    ('USER_ACTIVATED',   'Aktiviran'),
    ('USER_DEACTIVATED', 'Deaktiviran'),
    ('PASSWORD_RESET',   'Reset lozinke'),
    ('AVATAR_UPDATED',   'Avatar'),
  ];

  Color _eventColor(String event) {
    if (event.contains('FAILURE') || event.contains('DELETED')) return AppColors.danger;
    if (event.contains('SUCCESS') || event.contains('ACTIVATED') || event.contains('CREATED')) return AppColors.success;
    if (event.contains('DEACTIVATED') || event.contains('RESET')) return AppColors.warning;
    return AppColors.adminTextTertiary;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool spinner = true}) async {
    if (spinner) setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.instance.getAuditLog(
        page: _page,
        size: _pageSize,
        eventType: _filterEvent,
      );
      final rows = (data['items'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (mounted) {
        setState(() {
          _rows  = rows;
          _total = data['total'] as int? ?? rows.length;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = friendlyError(e); });
    }
  }

  void _setFilter(String? event) {
    setState(() {
      _filterEvent = event;
      _page = 0;
    });
    _load();
  }

  void _goPage(int page) {
    setState(() => _page = page);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    final totalPages = (_total / _pageSize).ceil();
    final from = _page * _pageSize + 1;
    final to   = _page * _pageSize + _rows.length;

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _load(spinner: false),
          color: c.accent,
          backgroundColor: c.bg2,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [

              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Audit log',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.4),
                      ),
                      const SizedBox(height: 4),
                      Text('Hronološki zapis akcija u sistemu',
                        style: TextStyle(fontSize: 12, color: c.textTertiary)),
                    ],
                  ),
                ),
              ),

              // Filter chips
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _chip('Sve', null, c),
                      ..._filterOptions.map((o) => _chip(o.$2, o.$1, c)),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              if (_loading)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (_error != null)
                SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.error_outline,
                    title: 'Greška',
                    description: _error!,
                  ),
                )
              else if (_rows.isEmpty)
                SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.history,
                    title: 'Nema zapisa',
                    description: 'Nema aktivnosti za izabrani filter.',
                  ),
                )
              else ...[

                // Rows
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.bg1,
                        border: Border.all(color: c.borderSubtle),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Column(
                          children: List.generate(_rows.length, (i) {
                            final r = _rows[i];
                            final event  = r['eventType'] as String? ?? '';
                            final label  = _eventLabel[event] ?? event.toLowerCase();
                            final color  = _eventColor(event);
                            final tsMs   = r['createdAt'] as int?;
                            final ts     = tsMs != null
                                ? _fmtTs(DateTime.fromMillisecondsSinceEpoch(tsMs))
                                : '—';
                            final actor  = r['actorEmail'] as String? ?? '—';
                            final target = r['targetEmail'] as String? ?? '—';
                            final ip     = r['ipAddress'] as String? ?? '';

                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: i < _rows.length - 1 ? c.borderSubtle : Colors.transparent,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(children: [
                                        Container(
                                          width: 6, height: 6,
                                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          label,
                                          style: GoogleFonts.jetBrainsMono(fontSize: 11, color: c.textSecondary),
                                        ),
                                      ]),
                                      Text(
                                        ts,
                                        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: c.textTertiary),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    actor,
                                    style: TextStyle(fontSize: 12, color: c.textPrimary),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(children: [
                                    Expanded(
                                      child: Text(
                                        '→ $target',
                                        style: TextStyle(fontSize: 11, color: c.textTertiary),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      ip,
                                      style: GoogleFonts.jetBrainsMono(fontSize: 10, color: c.textTertiary),
                                    ),
                                  ]),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),

                // Pagination bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$from–$to / $_total',
                          style: TextStyle(fontSize: 11, color: c.textTertiary),
                        ),
                        Row(children: [
                          _pageBtn('‹', _page > 0, () => _goPage(_page - 1), c),
                          const SizedBox(width: 4),
                          _pageBtn('›', _page < totalPages - 1, () => _goPage(_page + 1), c),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, String? value, RoleColors c) {
    final active = _filterEvent == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => _setFilter(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? c.accent.withValues(alpha: 0.15) : c.bg2,
            border: Border.all(color: active ? c.accent : c.borderSubtle),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? c.accent : c.textSecondary,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  String _fmtTs(DateTime dt) {
    final d = dt.toLocal();
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${pad(d.month)}-${pad(d.day)} ${pad(d.hour)}:${pad(d.minute)}';
  }

  Widget _pageBtn(String label, bool enabled, VoidCallback onTap, RoleColors c) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 30, height: 30,
        decoration: BoxDecoration(
          border: Border.all(color: c.borderSubtle),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 12,
              color: enabled ? c.textPrimary : c.textQuaternary,
            ),
          ),
        ),
      ),
    );
  }
}
