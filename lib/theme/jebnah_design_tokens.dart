import 'package:flutter/material.dart';

/// Unified Jebnah Design Tokens (1:1 parity with Jebnah Web `globals.css`)
class JebnahTokens {
  JebnahTokens._();

  // Brand Navy Gradient Stops
  static const Color navyLight = Color(0xFF163B8C); // 0% stop
  static const Color navyMid = Color(0xFF0B1E48); // 50% stop
  static const Color navyDark = Color(0xFF050E23); // 100% stop
  static const Color navySurfaceDark = Color(0xFF0B1E48);
  static const Color navyCardDark = Color(0xFF0F2149);
  static const Color navyInputDark = Color(0xFF071430);

  // Brand Green (Accent / Price / CTA)
  static const Color green = Color(0xFF6BA536);
  static const Color greenHover = Color(0xFF5B8F2E);
  static const Color greenLight = Color(0xFFF0F8EC);
  static const Color greenDarkTint = Color(0x266BA536);

  // Semantic Accents
  static const Color rose = Color(0xFFE11D48);
  static const Color roseLight = Color(0xFFFFE4E6);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberTint = Color(0xFFFEF3C7);
  static const Color amberDarkTint = Color(0x26F59E0B);
  static const Color orange = Color(0xFFEA580C);
  static const Color orangeTint = Color(0xFFFFEDD5);
  static const Color orangeDarkTint = Color(0x26EA580C);

  // Light Mode Neutrals
  static const Color bgLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color surfaceMutedLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textLight = Color(0xFF0F172A);
  static const Color mutedLight = Color(0xFF64748B);

  // Dark Mode Neutrals
  static const Color bgDark = Color(0xFF050E23);
  static const Color surfaceDark = Color(0xFF0B1E48);
  static const Color surfaceMutedDark = Color(0xFF112552);
  static const Color borderDark = Color(0xFF1E293B);
  static const Color textDark = Color(0xFFF8FAFC);
  static const Color mutedDark = Color(0xFF94A3B8);

  // Radii
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radius2xl = 24.0;
  static const double radiusFull = 999.0;

  // Brand Hero Radial Gradient (matching web `--brand-radial`)
  static const RadialGradient brandRadialGradient = RadialGradient(
    center: Alignment(0.5, -0.1),
    radius: 1.45,
    colors: [navyLight, navyMid, navyDark],
    stops: [0.0, 0.5, 1.0],
  );

  // Context-aware helpers
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      isDark(context) ? bgDark : bgLight;

  static Color surface(BuildContext context) =>
      isDark(context) ? surfaceDark : surfaceLight;

  static Color surfaceMuted(BuildContext context) =>
      isDark(context) ? surfaceMutedDark : surfaceMutedLight;

  static Color card(BuildContext context) =>
      isDark(context) ? navyCardDark : bgLight;

  static Color border(BuildContext context) =>
      isDark(context) ? borderDark : borderLight;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? textDark : textLight;

  static Color textMuted(BuildContext context) =>
      isDark(context) ? mutedDark : mutedLight;

  static Color greenTint(BuildContext context) =>
      isDark(context) ? greenDarkTint : greenLight;

  static List<BoxShadow> cardShadow(BuildContext context) {
    if (isDark(context)) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.30),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ];
    }
    return [
      BoxShadow(
        color: textLight.withValues(alpha: 0.06),
        blurRadius: 12,
        spreadRadius: -2,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: textLight.withValues(alpha: 0.04),
        blurRadius: 3,
        spreadRadius: -1,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> productImageShadow(BuildContext context) {
    if (isDark(context)) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];
    }
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.07),
        blurRadius: 20,
        spreadRadius: -5,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.03),
        blurRadius: 8,
        spreadRadius: -4,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> bottomNavShadow(BuildContext context) {
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark(context) ? 0.35 : 0.07),
        blurRadius: 20,
        offset: const Offset(0, -4),
      ),
    ];
  }
}
