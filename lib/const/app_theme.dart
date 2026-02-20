import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Core brand colors - Blue as primary
  static const Color primary = Color(0xFF2980B9); // Blue
  static const Color onPrimary = Colors.white;
  static const Color primaryContainer =
      Color(0xFFD0E8FF); // Light blue for containers
  static const Color onPrimaryContainer =
      Color(0xFF001E36); // Dark text for blue containers

  // Orange as secondary accent
  static const Color secondary = Color(0xFFE67E22); // Aesthetic orange
  static const Color onSecondary = Colors.white; // White text on orange
  static const Color secondaryContainer =
      Color(0xFFFFE8D5); // Light orange for containers
  static const Color onSecondaryContainer =
      Color(0xFF2C1600); // Dark brown for text on orange containers

  // Adjusted tertiary color - e.g., a teal or green to complement blue and orange
  static const Color tertiary = Color(0xFF16A085); // Teal/Green
  static const Color onTertiary = Colors.white;
  static const Color tertiaryContainer =
      Color(0xFFC8F0E5); // Light teal/green for containers
  static const Color onTertiaryContainer =
      Color(0xFF002018); // Dark text for tertiary containers

  // Gray foundation (Neutral)
  static const Color background = Color(0xFFF5F6FA); // Light grey background
  static const Color onBackground =
      Color(0xFF1B1B1F); // Dark text on backgrounds

  static const Color surface = Colors.white;
  static const Color onSurface = Color(0xFF1B1B1F); // Dark text on surface

  static const Color surfaceVariant =
      Color(0xFFE7E0EC); // Light gray for cards, chips, etc.
  static const Color onSurfaceVariant =
      Color(0xFF49454F); // Medium gray text for subtle elements

  // Outline colors
  static const Color outline = Color(0xFF79747E); // Medium gray for borders
  static const Color outlineVariant =
      Color(0xFFCAC4D0); // Light gray for dividers

  // Error states - updated to match blue theme better
  static const Color error = Color(0xFFBA1A1A); // Standard M3 error red
  static const Color onError = Colors.white;
  static const Color errorContainer =
      Color(0xFFFFDAD6); // Light red for error containers
  static const Color onErrorContainer =
      Color(0xFF410002); // Dark text for error containers

  // Inverse colors (for dark surfaces like snackbars)
  static const Color inverseSurface = Color(0xFF313033); // Dark surface
  static const Color onInverseSurface =
      Color(0xFFF4EFF4); // Light text on dark surface
  static const Color inversePrimary =
      Color(0xFF9ACBFF); // Light blue for dark backgrounds

  // Other system colors
  static const Color shadow = Colors.black;
  static const Color scrim = Colors.black;
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    tertiary: AppColors.tertiary,
    onTertiary: AppColors.onTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    background: AppColors.background,
    onBackground: AppColors.onBackground,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    surfaceVariant: AppColors.surfaceVariant,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
    inverseSurface: AppColors.inverseSurface,
    onInverseSurface: AppColors.onInverseSurface,
    inversePrimary: AppColors.inversePrimary,
    shadow: AppColors.shadow,
    scrim: AppColors.scrim,
  ),
  scaffoldBackgroundColor: AppColors.background,
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.primary,
    // Uses new primary blue
    foregroundColor: AppColors.onPrimary,
    elevation: 2,
    titleTextStyle: GoogleFonts.cairo(
      color: AppColors.onPrimary,
      fontWeight: FontWeight.bold,
      fontSize: 20,
    ),
    iconTheme: const IconThemeData(color: AppColors.onPrimary),
  ),
  textTheme: GoogleFonts.cairoTextTheme().copyWith(
    bodyLarge: GoogleFonts.cairo(fontSize: 18, color: AppColors.onBackground),
    bodyMedium: GoogleFonts.cairo(fontSize: 16, color: AppColors.onBackground),
    bodySmall: GoogleFonts.cairo(fontSize: 14, color: AppColors.onBackground),
    titleLarge: GoogleFonts.cairo(
        fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
    // Uses new primary blue
    titleMedium: GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primary), // Uses new primary blue
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary, // Uses new primary blue
      foregroundColor: AppColors.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.outline), // Use M3 outline color
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.primary, width: 2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
          color: AppColors.outlineVariant), // Lighter outline when not focused
    ),
    labelStyle: GoogleFonts.cairo(color: AppColors.primary),
    // Uses new primary blue
    hintStyle: GoogleFonts.cairo(
        color: AppColors.onSurfaceVariant), // Subtle hint text
  ),
  cardTheme: CardTheme(
    color: AppColors.surface,
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: AppColors.secondary, // Orange FAB for accent
    foregroundColor: AppColors.onSecondary,
  ),
);
