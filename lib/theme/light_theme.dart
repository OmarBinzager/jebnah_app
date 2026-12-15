import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'jebnah_design_tokens.dart';

ThemeData light = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  fontFamily: GoogleFonts.ibmPlexSansArabic().fontFamily,
  primaryColor: JebnahTokens.navyMid,
  secondaryHeaderColor: JebnahTokens.greenLight,
  scaffoldBackgroundColor: JebnahTokens.bgLight,
  cardColor: JebnahTokens.bgLight,
  canvasColor: JebnahTokens.surfaceLight,
  dividerColor: JebnahTokens.borderLight,
  focusColor: JebnahTokens.navyLight.withValues(alpha: 0.25),
  hintColor: JebnahTokens.mutedLight,
  shadowColor: JebnahTokens.textLight.withValues(alpha: 0.08),
  textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(
    const TextTheme(
      displayLarge: TextStyle(color: JebnahTokens.textLight),
      displayMedium: TextStyle(color: JebnahTokens.textLight),
      displaySmall: TextStyle(color: JebnahTokens.textLight),
      headlineLarge: TextStyle(color: JebnahTokens.textLight),
      headlineMedium: TextStyle(color: JebnahTokens.textLight),
      headlineSmall: TextStyle(color: JebnahTokens.textLight),
      titleLarge: TextStyle(color: JebnahTokens.textLight),
      titleMedium: TextStyle(color: JebnahTokens.textLight),
      titleSmall: TextStyle(color: JebnahTokens.textLight),
      bodyLarge: TextStyle(color: JebnahTokens.textLight),
      bodyMedium: TextStyle(color: JebnahTokens.textLight),
      bodySmall: TextStyle(color: JebnahTokens.mutedLight),
      labelLarge: TextStyle(color: JebnahTokens.textLight),
      labelMedium: TextStyle(color: JebnahTokens.mutedLight),
      labelSmall: TextStyle(color: JebnahTokens.mutedLight),
    ),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: JebnahTokens.bgLight,
    foregroundColor: JebnahTokens.textLight,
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
    color: JebnahTokens.bgLight,
    surfaceTintColor: Colors.transparent,
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: JebnahTokens.bgLight,
    surfaceTintColor: Colors.transparent,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: JebnahTokens.bgLight,
    surfaceTintColor: Colors.transparent,
  ),
  colorScheme: ColorScheme(
    brightness: Brightness.light,
    primary: JebnahTokens.navyMid,
    onPrimary: Colors.white,
    secondary: JebnahTokens.green,
    onSecondary: Colors.white,
    error: JebnahTokens.rose,
    onError: Colors.white,
    surface: JebnahTokens.bgLight,
    onSurface: JebnahTokens.textLight,
    outline: JebnahTokens.borderLight,
    shadow: JebnahTokens.textLight.withValues(alpha: 0.08),
  ),
);
