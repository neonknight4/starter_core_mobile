import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/role_colors.dart';
import 'services/auth_service.dart';
import 'services/api_service.dart';
import 'screens/index_screen.dart';
import 'screens/shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();
  ApiService.instance.init();
  runApp(const StarterCoreApp());
}

class StarterCoreApp extends StatefulWidget {
  const StarterCoreApp({super.key});

  @override
  State<StarterCoreApp> createState() => _StarterCoreAppState();
}

class _StarterCoreAppState extends State<StarterCoreApp> {
  bool _loggedIn = false;
  String _role = 'user';

  @override
  void initState() {
    super.initState();
    _loggedIn = AuthService.instance.isLoggedIn;
    _role     = AuthService.instance.role;
  }

  void _onLogin(String role) {
    setState(() { _loggedIn = true; _role = role; });
  }

  void _onLogout() {
    AuthService.instance.logout();
    setState(() { _loggedIn = false; _role = 'user'; });
  }

  @override
  Widget build(BuildContext context) {
    return RoleColorsProvider(
      role: _role,
      colors: RoleColors.forRole(_role),
      child: MaterialApp(
        title: 'Starter Core',
        debugShowCheckedModeBanner: false,
        theme: _role == 'superadmin' ? AppTheme.superadmin()
             : _role == 'admin'      ? AppTheme.admin()
             : AppTheme.user(),
        home: _loggedIn
            ? ShellScreen(role: _role, onLogout: _onLogout)
            : IndexScreen(onLogin: _onLogin),
      ),
    );
  }
}
