// Defines the global color palette used throughout the application.

import 'package:flutter/material.dart';

class AppColors {
  static const Color navy = Color(0xFF0F172A);
  static const Color slateBg = Color(0xFFF8FAFC);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color textMain = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);

  static const Color tileGreen = Color(0xFF10B981);
  static const Color tileOrange = Color(0xFFF59E0B);
  static const Color tileRed = Color(0xFFEF4444);
  static const Color tilePurple = Color(0xFF8B5CF6);

  static const Color darkBg = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF151D2E);
  static const Color darkCard = Color(0xFF1A2332);
  static const Color darkDivider = Color(0xFF243044);
  static const Color darkTextMain = Color(0xFFE2E8F0);
  static const Color darkTextMuted = Color(0xFF94A3B8);

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color cardBg(BuildContext context) =>
      _isDark(context) ? darkCard : Colors.white;

  static Color scaffoldBg(BuildContext context) =>
      _isDark(context) ? darkBg : slateBg;

  static Color surfaceBg(BuildContext context) =>
      _isDark(context) ? darkSurface : Colors.white;

  static Color mainText(BuildContext context) =>
      _isDark(context) ? darkTextMain : textMain;

  static Color mutedText(BuildContext context) =>
      _isDark(context) ? darkTextMuted : textMuted;

  static Color headerText(BuildContext context) =>
      _isDark(context) ? Colors.white : navy;

  static Color dividerColor(BuildContext context) =>
      _isDark(context) ? darkDivider : Colors.grey.withValues(alpha: 0.1);

  static Color navBarBg(BuildContext context) =>
      _isDark(context) ? darkSurface : navy;

  static Color shadowColor(BuildContext context) =>
      _isDark(context) ? Colors.black.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.02);

  static Color borderColor(BuildContext context) =>
      _isDark(context) ? darkDivider : Colors.black.withValues(alpha: 0.04);
}
