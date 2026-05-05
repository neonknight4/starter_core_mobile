import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/role_colors.dart';
import '../../widgets/avatar_widget.dart';
import '../../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String _fullName;
  late String _initials;
  late int? _userId;

  @override
  void initState() {
    super.initState();
    _fullName = AuthService.instance.fullName;
    _userId   = AuthService.instance.userId;
    _initials = _buildInitials(_fullName);
  }

  String _buildInitials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  String get _greeting {
    final first = _fullName.trim().split(' ').where((p) => p.isNotEmpty).firstOrNull ?? 'Korisniče';
    return 'Zdravo, $first';
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: CustomScrollView(slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      _todayLabel(),
                      style: TextStyle(fontSize: 13, color: c.textTertiary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _greeting,
                      style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w500, letterSpacing: -0.48,
                      ),
                    ),
                  ]),
                  if (_userId != null)
                    UserAvatar(
                      userId: _userId!,
                      hasAvatar: false,
                      initials: _initials,
                      size: 38,
                      borderRadius: 19,
                      bgColor: c.bg3,
                      textColor: c.textPrimary,
                    )
                  else
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: c.bg3,
                        border: Border.all(color: c.borderDefault),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          _initials,
                          style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600, color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Hero card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.bg1,
                  border: Border.all(color: c.borderSubtle),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(children: [
                  Positioned(
                    top: -40, right: -40,
                    child: Container(
                      width: 180, height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [c.accentSoft, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PRVI KORACI',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 9, color: c.textTertiary, letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Tvoj prostor je spreman.',
                        style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w500, height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Završi profil i podesi obaveštenja da bi izvukao maksimum.',
                        style: TextStyle(
                          fontSize: 13, color: c.textSecondary, height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: 1 / 3,
                          backgroundColor: c.bg3,
                          color: c.accent,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '1 / 3',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11, color: c.textTertiary,
                            ),
                          ),
                          Text(
                            'Završeno',
                            style: TextStyle(fontSize: 11, color: c.textTertiary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ]),
              ),
            ),
          ),

          // Quick actions header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                'BRZE AKCIJE',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10, color: c.textTertiary, letterSpacing: 1.2,
                ),
              ),
            ),
          ),

          // Quick action grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.4,
                children: [
                  _QuickAction(
                    label: 'Popuni profil',
                    step: '01',
                    done: true,
                    icon: Icons.person_outline,
                  ),
                  _QuickAction(
                    label: 'Obaveštenja',
                    step: '02',
                    done: false,
                    icon: Icons.notifications_outlined,
                  ),
                  _QuickAction(
                    label: 'Pozovi tim',
                    step: '03',
                    locked: true,
                    icon: Icons.group_outlined,
                  ),
                  _QuickAction(
                    label: 'Centar pomoći',
                    step: '04',
                    locked: false,
                    icon: Icons.help_outline,
                  ),
                ],
              ),
            ),
          ),

          // Activity header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                'AKTIVNOST',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10, color: c.textTertiary, letterSpacing: 1.2,
                ),
              ),
            ),
          ),

          // Empty activity
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                decoration: BoxDecoration(
                  color: c.bg1,
                  border: Border.all(
                    color: c.borderDefault,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: c.bg3,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.grid_view_outlined, size: 18, color: c.textTertiary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Još nema aktivnosti',
                    style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pojaviće se kad budeš pravio nešto novo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: c.textTertiary),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  String _todayLabel() {
    final now = DateTime.now();
    const days = ['Nedelja', 'Ponedeljak', 'Utorak', 'Sreda', 'Četvrtak', 'Petak', 'Subota'];
    const months = ['jan', 'feb', 'mar', 'apr', 'maj', 'jun', 'jul', 'avg', 'sep', 'okt', 'nov', 'dec'];
    return '${days[now.weekday % 7]}, ${now.day}. ${months[now.month - 1]}';
  }
}

class _QuickAction extends StatelessWidget {
  final String label, step;
  final bool done, locked;
  final IconData icon;

  const _QuickAction({
    required this.label,
    required this.step,
    this.done = false,
    this.locked = false,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Opacity(
      opacity: locked ? 0.5 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.bg1,
          border: Border.all(
            color: done ? c.accentBorder : c.borderSubtle,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 18, color: c.textTertiary),
                  Text(
                    step,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9, color: c.textTertiary, letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary,
                ),
              ),
            ],
          ),
          if (done)
            Positioned(
              top: 0, right: 0,
              child: Icon(Icons.check, size: 14, color: c.accentText),
            ),
        ]),
      ),
    );
  }
}
