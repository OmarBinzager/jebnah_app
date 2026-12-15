import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'jebnah_design_tokens.dart';

ThemeData dark = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: GoogleFonts.ibmPlexSansArabic().fontFamily,
  primaryColor: JebnahTokens.green,
  secondaryHeaderColor: JebnahTokens.navySurfaceDark,
  scaffoldBackgroundColor: JebnahTokens.bgDark,
  cardColor: JebnahTokens.navyCardDark,
  canvasColor: JebnahTokens.navySurfaceDark,
  dividerColor: JebnahTokens.borderDark,
  focusColor: JebnahTokens.green.withValues(alpha: 0.30),
  hintColor: JebnahTokens.mutedDark,
  shadowColor: Colors.black.withValues(alpha: 0.45),
  textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(
    const TextTheme(
      displayLarge: TextStyle(color: JebnahTokens.textDark),
      displayMedium: TextStyle(color: JebnahTokens.textDark),
      displaySmall: TextStyle(color: JebnahTokens.textDark),
      headlineLarge: TextStyle(color: JebnahTokens.textDark),
      headlineMedium: TextStyle(color: JebnahTokens.textDark),
      headlineSmall: TextStyle(color: JebnahTokens.textDark),
      titleLarge: TextStyle(color: JebnahTokens.textDark),
      titleMedium: TextStyle(color: JebnahTokens.textDark),
      titleSmall: TextStyle(color: JebnahTokens.textDark),
      bodyLarge: TextStyle(color: JebnahTokens.textDark),
      bodyMedium: TextStyle(color: JebnahTokens.textDark),
      bodySmall: TextStyle(color: JebnahTokens.mutedDark),
      labelLarge: TextStyle(color: JebnahTokens.textDark),
      labelMedium: TextStyle(color: JebnahTokens.mutedDark),
      labelSmall: TextStyle(color: JebnahTokens.mutedDark),
    ),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: JebnahTokens.bgDark,
    foregroundColor: JebnahTokens.textDark,
    elevation: 0,
    scrolledUnderElevation: 0.5,
    surfaceTintColor: Colors.transparent,
  ),
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
    },
  ),
  popupMenuTheme: const PopupMenuThemeData(
    color: JebnahTokens.navyCardDark,
    surfaceTintColor: Colors.transparent,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: JebnahTokens.navyCardDark,
    surfaceTintColor: Colors.transparent,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: JebnahTokens.navyCardDark,
    surfaceTintColor: Colors.transparent,
  ),
  colorScheme: ColorScheme(
    brightness: Brightness.dark,
    primary: JebnahTokens.green,
    onPrimary: Colors.white,
    secondary: JebnahTokens.navyLight,
    onSecondary: Colors.white,
    error: JebnahTokens.rose,
    onError: Colors.white,
    surface: JebnahTokens.navyCardDark,
    onSurface: JebnahTokens.textDark,
    outline: JebnahTokens.borderDark,
    shadow: Colors.black.withValues(alpha: 0.45),
  ),
);
