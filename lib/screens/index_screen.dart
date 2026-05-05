import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import 'onboarding_screen.dart';
import 'login_screen.dart';

class IndexScreen extends StatefulWidget {
  final void Function(String role) onLogin;
  const IndexScreen({super.key, required this.onLogin});

  @override
  State<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends State<IndexScreen> {
  bool _showLogin    = false;
  bool _showOnboard  = false;

  void _enter() {
    if (!AuthService.instance.hasOnboarded) {
      setState(() => _showOnboard = true);
    } else {
      setState(() => _showLogin = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboard) {
      return OnboardingScreen(onDone: (_) {
        setState(() { _showOnboard = false; _showLogin = true; });
      });
    }
    if (_showLogin) {
      return LoginScreen(onLogin: widget.onLogin);
    }
    return Scaffold(
      backgroundColor: AppColors.adminBg0,
      body: Stack(children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.35),
                radius: 0.8,
                colors: [AppColors.adminAccentSoft, Colors.transparent],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'internal · v0.1.0',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          color: AppColors.adminTextTertiary,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _LogoMark(size: 48),
                      const SizedBox(height: 24),
                      const Text(
                        'starter core',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -1.0,
                          height: 1.05,
                          color: AppColors.adminTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Interna aplikacija. Pristup nalogom\ndobijenim od administratora.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.adminTextSecondary,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _enter,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminTextPrimary,
                      foregroundColor: AppColors.adminBg0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Prijava',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '© 2026 starter core · build a3f9c',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    color: AppColors.adminTextTertiary,
                    letterSpacing: 0.6,
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _LogoMark extends StatelessWidget {
  final double size;
  const _LogoMark({this.size = 32});

  @override
  Widget build(BuildContext context) {
    final unit = size / 28;
    return SizedBox(
      width: size, height: size,
      child: Stack(children: [
        Positioned(
          left: 3 * unit, top: 3 * unit,
          child: Container(
            width: 14 * unit, height: 14 * unit,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3 * unit),
              border: Border.all(
                color: AppColors.adminTextPrimary.withValues(alpha:0.5),
                width: 1.5,
              ),
            ),
          ),
        ),
        Positioned(
          left: 11 * unit, top: 11 * unit,
          child: Container(
            width: 14 * unit, height: 14 * unit,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3 * unit),
              color: AppColors.adminTextPrimary,
            ),
          ),
        ),
      ]),
    );
  }
}
