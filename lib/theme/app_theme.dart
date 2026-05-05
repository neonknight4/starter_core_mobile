import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ============ ADMIN (tamna) ============
  static const adminBg0 = Color(0xFF0A0A0C);
  static const adminBg1 = Color(0xFF101014);
  static const adminBg2 = Color(0xFF16161B);
  static const adminBg3 = Color(0xFF1C1C22);
  static const adminBg4 = Color(0xFF242430);

  static const adminBorderSubtle  = Color(0x0FFFFFFF);
  static const adminBorderDefault = Color(0x17FFFFFF);
  static const adminBorderStrong  = Color(0x24FFFFFF);

  static const adminTextPrimary    = Color(0xFFF4F4F6);
  static const adminTextSecondary  = Color(0xFFA8A8B3);
  static const adminTextTertiary   = Color(0xFF6B6B78);
  static const adminTextQuaternary = Color(0xFF46464F);

  static const adminAccent       = Color(0xFF8B7FE8);
  static const adminAccentSoft   = Color(0x288B7FE8);
  static const adminAccentBorder = Color(0x668B7FE8);
  static const adminAccentText   = Color(0xFFB5ADF0);

  // ============ SUPERADMIN (ista baza kao admin, violet akcent) ============
  static const superadminAccent       = Color(0xFFA78BFA);
  static const superadminAccentSoft   = Color(0x28A78BFA);
  static const superadminAccentBorder = Color(0x66A78BFA);
  static const superadminAccentText   = Color(0xFFC4B5FD);

  // ============ USER (svetlija) ============
  static const userBg0 = Color(0xFF1A1A22);
  static const userBg1 = Color(0xFF21212B);
  static const userBg2 = Color(0xFF282833);
  static const userBg3 = Color(0xFF30303D);
  static const userBg4 = Color(0xFF3A3A48);

  static const userBorderSubtle  = Color(0x14FFFFFF);
  static const userBorderDefault = Color(0x1FFFFFFF);
  static const userBorderStrong  = Color(0x2EFFFFFF);

  static const userTextPrimary    = Color(0xFFF7F7FA);
  static const userTextSecondary  = Color(0xFFBDBDC8);
  static const userTextTertiary   = Color(0xFF82828F);
  static const userTextQuaternary = Color(0xFF55555F);

  static const userAccent       = Color(0xFF55C5C2);
  static const userAccentSoft   = Color(0x2E55C5C2);
  static const userAccentBorder = Color(0x7355C5C2);
  static const userAccentText   = Color(0xFF8AE0DD);

  // ============ Semantic ============
  static const success = Color(0xFF6BC99B);
  static const warning = Color(0xFFE5B65A);
  static const danger  = Color(0xFFE26666);
}

class AppTheme {
  static ThemeData admin() => _build(
    bg: AppColors.adminBg0,
    surface: AppColors.adminBg1,
    accent: AppColors.adminAccent,
    textPrimary: AppColors.adminTextPrimary,
    textSecondary: AppColors.adminTextSecondary,
    border: AppColors.adminBorderDefault,
  );

  static ThemeData superadmin() => _build(
    bg: AppColors.adminBg0,
    surface: AppColors.adminBg1,
    accent: AppColors.superadminAccent,
    textPrimary: AppColors.adminTextPrimary,
    textSecondary: AppColors.adminTextSecondary,
    border: AppColors.adminBorderDefault,
  );

  static ThemeData user() => _build(
    bg: AppColors.userBg0,
    surface: AppColors.userBg1,
    accent: AppColors.userAccent,
    textPrimary: AppColors.userTextPrimary,
    textSecondary: AppColors.userTextSecondary,
    border: AppColors.userBorderDefault,
  );

  static ThemeData _build({
    required Color bg,
    required Color surface,
    required Color accent,
    required Color textPrimary,
    required Color textSecondary,
    required Color border,
  }) {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: base.colorScheme.copyWith(
        primary: accent,
        secondary: accent,
        surface: surface,
        onPrimary: bg,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: TextStyle(color: textSecondary, fontSize: 14),
        labelStyle: TextStyle(color: textSecondary, fontSize: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: textPrimary,
          foregroundColor: bg,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border),
        ),
      ),
    );
  }
}
