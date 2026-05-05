import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.instance.getDashboard();
      if (mounted) setState(() { _data = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  int _get(String key) => _data?[key] as int? ?? 0;

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: c.accent,
          backgroundColor: c.bg2,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dashboard',
                        style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pregled stanja sistema',
                        style: TextStyle(fontSize: 13, color: c.textTertiary),
                      ),
                    ],
                  ),
                ),
              ),

              if (_loading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline, size: 32, color: AppColors.danger),
                        const SizedBox(height: 12),
                        Text('Greška pri učitavanju',
                          style: TextStyle(fontSize: 14, color: c.textSecondary)),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: _load,
                          child: const Text('Pokušaj ponovo'),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                // Korisnici
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _SectionLabel('KORISNICI'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: _StatCard(
                          label: 'Ukupno', value: _get('totalUsers'),
                          icon: Icons.people_outline, c: c,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(
                          label: 'Aktivni', value: _get('activeUsers'),
                          icon: Icons.check_circle_outline,
                          c: c, dot: AppColors.success,
                        )),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: _StatCard(
                          label: 'Neaktivni', value: _get('inactiveUsers'),
                          icon: Icons.block_outlined,
                          c: c, dot: AppColors.danger,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(
                          label: 'Na čekanju', value: _get('pendingOnboarding'),
                          icon: Icons.hourglass_empty_outlined,
                          c: c, dot: AppColors.warning,
                        )),
                      ]),
                    ]),
                  ),
                ),

                // Uloge
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: _SectionLabel('ULOGE'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Row(children: [
                      Expanded(child: _StatCard(
                        label: 'Regularni', value: _get('regularUsers'),
                        icon: Icons.person_outline, c: c,
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: _StatCard(
                        label: 'Admin', value: _get('adminUsers'),
                        icon: Icons.shield_outlined,
                        c: c, accentColor: c.accent,
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: _StatCard(
                        label: 'Superadmin', value: _get('superadminUsers'),
                        icon: Icons.verified_outlined,
                        c: c, accentColor: AppColors.superadminAccent,
                      )),
                    ]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Text(
      text,
      style: GoogleFonts.jetBrainsMono(
        fontSize: 10, color: c.textTertiary, letterSpacing: 1.4,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final RoleColors c;
  final Color? dot;
  final Color? accentColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.c,
    this.dot,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.bg1,
        border: Border.all(color: c.borderSubtle),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 16, color: accentColor ?? c.textTertiary),
              if (dot != null)
                Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 26, fontWeight: FontWeight.w600,
              color: accentColor ?? c.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}
