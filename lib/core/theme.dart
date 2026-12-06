import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const midnight = Color(0xFF0A1229);
  static const navy = Color(0xFF111C3F);
  static const lapis = Color(0xFF1C2C60);
  static const gold = Color(0xFFD6B25E);
  static const goldSoft = Color(0xFFEBD9A3);
  static const parchment = Color(0xFFF3E9CF);
  static const ink = Color(0xFF211A0D);
  static const text = Color(0xFFEFF1F8);
  static const muted = Color(0xFF9AA4C4);
  static const live = Color(0xFFE5484D);

  /// Color with opacity (0..1) without relying on deprecated APIs.
  static Color a(Color c, double opacity) =>
      c.withAlpha(math.max(0, math.min(255, (opacity * 255).round())));
}

class AppText {
  AppText._();

  /// Quran text (Uthmani look).
  static TextStyle quran(double size, {Color? color, double height = 2.0}) =>
      GoogleFonts.amiriQuran(
          fontSize: size, height: height, color: color ?? AppColors.text);

  /// Surah names and headings.
  static TextStyle display(double size, {Color? color, FontWeight? weight}) =>
      GoogleFonts.amiri(
          fontSize: size,
          color: color ?? AppColors.text,
          fontWeight: weight ?? FontWeight.w700,
          height: 1.35);

  /// Interface text.
  static TextStyle ui(double size,
          {Color? color, FontWeight? weight, double? height}) =>
      GoogleFonts.tajawal(
          fontSize: size,
          color: color ?? AppColors.text,
          fontWeight: weight,
          height: height);
}

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.midnight,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.ink,
      secondary: AppColors.goldSoft,
      onSecondary: AppColors.ink,
      surface: AppColors.navy,
      onSurface: AppColors.text,
    ),
    textTheme: GoogleFonts.tajawalTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.text,
      titleTextStyle: AppText.display(22),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.navy,
      modalBackgroundColor: AppColors.navy,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.gold,
      inactiveTrackColor: AppColors.a(AppColors.gold, .25),
      thumbColor: AppColors.gold,
      overlayColor: AppColors.a(AppColors.gold, .12),
      trackHeight: 3,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.lapis,
      contentTextStyle: AppText.ui(14),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.gold),
  );
}
