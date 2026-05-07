import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/role_colors.dart';
import 'admin/dashboard_screen.dart';
import 'admin/users_screen.dart';
import 'admin/audit_log_screen.dart';
import 'admin/settings_screen.dart';
import 'user/home_screen.dart';
import 'shared/profile_screen.dart';

class ShellScreen extends StatefulWidget {
  final String role;
  final VoidCallback onLogout;

  const ShellScreen({super.key, required this.role, required this.onLogout});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  bool get _isAdmin => widget.role == 'admin' || widget.role == 'superadmin';

  List<_Tab> get _tabs {
    if (_isAdmin) {
      return [
        _Tab(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view, label: 'Dashboard'),
        _Tab(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Korisnici'),
        _Tab(icon: Icons.history_outlined, activeIcon: Icons.history, label: 'Audit log'),
        _Tab(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Podešavanja'),
        _Tab(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profil'),
      ];
    }
    return [
      _Tab(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Početna'),
      _Tab(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profil'),
    ];
  }

  Widget _buildPage(int index) {
    if (_isAdmin) {
      switch (index) {
        case 0: return DashboardScreen();
        case 1: return UsersScreen();
        case 2: return AuditLogScreen();
        case 3: return const SettingsScreen();
        case 4: return ProfileScreen(onLogout: widget.onLogout);
      }
    } else {
      switch (index) {
        case 0: return HomeScreen();
        case 1: return ProfileScreen(onLogout: widget.onLogout);
      }
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    final tabs = _tabs;
    final accent = widget.role == 'superadmin' ? AppColors.superadminAccent
                 : _isAdmin                    ? AppColors.adminAccent
                 : AppColors.userAccent;

    return Scaffold(
      backgroundColor: c.bg0,
      body: IndexedStack(
        index: _index,
        children: List.generate(tabs.length, _buildPage),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.bg1,
          border: Border(top: BorderSide(color: c.borderSubtle)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(tabs.length, (i) {
                final active = i == _index;
                final tab = tabs[i];
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _index = i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          active ? tab.activeIcon : tab.icon,
                          size: 22,
                          color: active ? accent : c.textTertiary,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 10,
                            color: active ? accent : c.textTertiary,
                            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab {
  final IconData icon, activeIcon;
  final String label;
  const _Tab({required this.icon, required this.activeIcon, required this.label});
}
