import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: Stack(children: [
          Center(
            child: Text(
              '403',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 180,
                fontWeight: FontWeight.w700,
                letterSpacing: -7.2,
                color: c.bg2,
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: c.bg2,
                      border: Border.all(color: c.borderDefault),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.lock_outline, color: AppColors.danger, size: 22),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'PRISTUP ODBIJEN',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10, color: AppColors.danger, letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Nemaš dozvolu\nza ovu stranicu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w500,
                      letterSpacing: -0.4, height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tvoj nalog ne sadrži potrebne privilegije.\nObrati se administratoru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13, color: c.textSecondary, height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.textPrimary,
                        side: BorderSide(color: c.borderDefault),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      child: const Text('← Nazad', style: TextStyle(fontSize: 13)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.textPrimary,
                        foregroundColor: c.bg0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      child: const Text('Početna', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  Text(
                    'ref · 4f3a-c8b1',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10, color: c.textTertiary, letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
