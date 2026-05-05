import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RoleColors {
  final Color bg0, bg1, bg2, bg3, bg4;
  final Color borderSubtle, borderDefault, borderStrong;
  final Color textPrimary, textSecondary, textTertiary, textQuaternary;
  final Color accent, accentSoft, accentBorder, accentText;

  const RoleColors._({
    required this.bg0, required this.bg1, required this.bg2,
    required this.bg3, required this.bg4,
    required this.borderSubtle, required this.borderDefault, required this.borderStrong,
    required this.textPrimary, required this.textSecondary,
    required this.textTertiary, required this.textQuaternary,
    required this.accent, required this.accentSoft,
    required this.accentBorder, required this.accentText,
  });

  static const RoleColors admin = RoleColors._(
    bg0: AppColors.adminBg0, bg1: AppColors.adminBg1,
    bg2: AppColors.adminBg2, bg3: AppColors.adminBg3, bg4: AppColors.adminBg4,
    borderSubtle: AppColors.adminBorderSubtle, borderDefault: AppColors.adminBorderDefault,
    borderStrong: AppColors.adminBorderStrong,
    textPrimary: AppColors.adminTextPrimary, textSecondary: AppColors.adminTextSecondary,
    textTertiary: AppColors.adminTextTertiary, textQuaternary: AppColors.adminTextQuaternary,
    accent: AppColors.adminAccent, accentSoft: AppColors.adminAccentSoft,
    accentBorder: AppColors.adminAccentBorder, accentText: AppColors.adminAccentText,
  );

  static const RoleColors superadmin = RoleColors._(
    bg0: AppColors.adminBg0, bg1: AppColors.adminBg1,
    bg2: AppColors.adminBg2, bg3: AppColors.adminBg3, bg4: AppColors.adminBg4,
    borderSubtle: AppColors.adminBorderSubtle, borderDefault: AppColors.adminBorderDefault,
    borderStrong: AppColors.adminBorderStrong,
    textPrimary: AppColors.adminTextPrimary, textSecondary: AppColors.adminTextSecondary,
    textTertiary: AppColors.adminTextTertiary, textQuaternary: AppColors.adminTextQuaternary,
    accent: AppColors.superadminAccent, accentSoft: AppColors.superadminAccentSoft,
    accentBorder: AppColors.superadminAccentBorder, accentText: AppColors.superadminAccentText,
  );

  static const RoleColors user = RoleColors._(
    bg0: AppColors.userBg0, bg1: AppColors.userBg1,
    bg2: AppColors.userBg2, bg3: AppColors.userBg3, bg4: AppColors.userBg4,
    borderSubtle: AppColors.userBorderSubtle, borderDefault: AppColors.userBorderDefault,
    borderStrong: AppColors.userBorderStrong,
    textPrimary: AppColors.userTextPrimary, textSecondary: AppColors.userTextSecondary,
    textTertiary: AppColors.userTextTertiary, textQuaternary: AppColors.userTextQuaternary,
    accent: AppColors.userAccent, accentSoft: AppColors.userAccentSoft,
    accentBorder: AppColors.userAccentBorder, accentText: AppColors.userAccentText,
  );

  static RoleColors forRole(String role) {
    if (role == 'superadmin') return superadmin;
    if (role == 'admin') return admin;
    return user;
  }
}

class RoleColorsProvider extends InheritedWidget {
  final RoleColors colors;
  final String role;

  const RoleColorsProvider({
    super.key,
    required this.colors,
    required this.role,
    required super.child,
  });

  static RoleColors of(BuildContext context) {
    final p = context.dependOnInheritedWidgetOfExactType<RoleColorsProvider>();
    assert(p != null, 'RoleColorsProvider not found in widget tree');
    return p!.colors;
  }

  static String roleOf(BuildContext context) {
    final p = context.dependOnInheritedWidgetOfExactType<RoleColorsProvider>();
    return p?.role ?? 'user';
  }

  @override
  bool updateShouldNotify(RoleColorsProvider old) => old.role != role;
}
