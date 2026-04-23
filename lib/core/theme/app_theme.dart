import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract class AppTheme {
  // ── Semantic colours ──────────────────────────────────────────────────────
  static const Color pending = Color(0xFF90CAF9); // blue-ish
  static const Color cooking = Color(0xFFFFB74D); // orange
  static const Color ready = Color(0xFF81C784); // green
  static const Color delayed = Color(0xFFEF5350); // red

  static const Color cardBackground = Color(0xFF1E1E2E);
  static const Color columnBackground = Color(0xFF13131F);
  static const Color headerBackground = Color(0xFF0D0D17);

  // ── FlexColorScheme dark theme ────────────────────────────────────────────
  static ThemeData get dark {
    return FlexThemeData.dark(
      scheme: FlexScheme.deepBlue,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 20,
      appBarStyle: FlexAppBarStyle.background,
      subThemesData: const FlexSubThemesData(
        interactionEffects: true,
        tintedDisabledControls: true,
        useM2StyleDividerInM3: true,
        inputDecoratorIsFilled: true,
        inputDecoratorBorderType: FlexInputBorderType.outline,
        alignedDropdown: true,
        navigationRailUseIndicator: true,
        navigationBarIndicatorSchemeColor: SchemeColor.secondary,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      primaryTextTheme:
          GoogleFonts.interTextTheme(ThemeData.dark().primaryTextTheme),
    );
  }
}
