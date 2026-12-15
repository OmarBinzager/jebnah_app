import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../common/providers/theme_provider.dart';
import '../theme/jebnah_design_tokens.dart';

class ColorResources {
  static Color getGreyColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.borderDark
        : JebnahTokens.borderLight;
  }

  static Color getDarkColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.surfaceDark
        : JebnahTokens.textLight;
  }

  static Color getFooterTextColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.textDark
        : JebnahTokens.mutedLight;
  }

  static Color getGreyLightColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.mutedDark
        : JebnahTokens.mutedLight;
  }

  static Color getCategoryBgColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.navyCardDark
        : JebnahTokens.surfaceMutedLight;
  }

  static Color getAppBarHeaderColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.navySurfaceDark
        : JebnahTokens.surfaceLight;
  }

  static Color getChatAdminColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.navyLight.withValues(alpha: 0.35)
        : JebnahTokens.greenLight;
  }

  static Color getSearchBg(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme
        ? JebnahTokens.navyInputDark
        : JebnahTokens.surfaceMutedLight;
  }

  static const Color cartShadowColor = Color(0xFF0F172A);
  static const Color ratingColor = JebnahTokens.amber;
  static const Color colorGreen = JebnahTokens.green;
  static const Color colorBlue = JebnahTokens.navyLight;
  static const Color redColor = JebnahTokens.rose;
  static const Color yellowColor = JebnahTokens.amber;
}
