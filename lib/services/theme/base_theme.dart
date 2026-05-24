import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';

final baseTheme = ThemeData(
  useMaterial3: true,
  fontFamily: GoogleFonts.inter().fontFamily,

  // Color Scheme
  colorScheme: ColorScheme.fromSeed(
    seedColor: EnumColors.secondary.color,
    primary: EnumColors.secondary.color,
    primaryContainer: EnumColors.secondaryLight.color,
    secondary: EnumColors.primary.color,
    secondaryContainer: EnumColors.primaryLight.color,
    tertiary: EnumColors.accent.color,
    surface: EnumColors.surface.color,
    surfaceContainerHighest: EnumColors.surfaceVariant.color,
    error: EnumColors.error.color,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: EnumColors.onSurface.color,
    onSurfaceVariant: EnumColors.onSurfaceVariant.color,
    outline: EnumColors.outline.color,
    brightness: Brightness.light,
  ),

  // App Bar Theme
  appBarTheme: AppBarTheme(
    backgroundColor: EnumColors.secondary.color,
    foregroundColor: Colors.white,
    elevation: 2,
    shadowColor: EnumColors.secondary.color.withOpacity(0.3),
    centerTitle: true,
    titleTextStyle: GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
    iconTheme: const IconThemeData(color: Colors.white),
  ),

  // Card Theme
  cardTheme: CardTheme(
    elevation: 4,
    shadowColor: Colors.black.withOpacity(0.1),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    color: EnumColors.background.color,
    surfaceTintColor: EnumColors.surface.color,
  ),

  // Elevated Button Theme
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: EnumColors.secondary.color,
      foregroundColor: Colors.white,
      elevation: 3,
      shadowColor: EnumColors.secondary.color.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      textStyle: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),

  // Input Decoration Theme
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: EnumColors.surface.color,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: EnumColors.outline.color),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: EnumColors.outline.color),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: EnumColors.secondary.color, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: EnumColors.error.color),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    labelStyle: GoogleFonts.inter(
      color: EnumColors.onSurfaceVariant.color,
      fontSize: 16,
    ),
    hintStyle: GoogleFonts.inter(
      color: EnumColors.onSurfaceVariant.color,
      fontSize: 16,
    ),
  ),

  // Text Theme
  textTheme: TextTheme(
    displayLarge: GoogleFonts.inter(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: EnumColors.onSurface.color,
    ),
    displayMedium: GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      color: EnumColors.onSurface.color,
    ),
    displaySmall: GoogleFonts.inter(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: EnumColors.onSurface.color,
    ),
    headlineLarge: GoogleFonts.inter(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: EnumColors.onSurface.color,
    ),
    headlineMedium: GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: EnumColors.onSurface.color,
    ),
    headlineSmall: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: EnumColors.onSurface.color,
    ),
    titleLarge: GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: EnumColors.onSurface.color,
    ),
    titleMedium: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: EnumColors.onSurface.color,
    ),
    titleSmall: GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: EnumColors.onSurface.color,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: EnumColors.onSurface.color,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: EnumColors.onSurface.color,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: EnumColors.onSurfaceVariant.color,
    ),
    labelLarge: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: EnumColors.onSurface.color,
    ),
    labelMedium: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: EnumColors.onSurfaceVariant.color,
    ),
    labelSmall: GoogleFonts.inter(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: EnumColors.onSurfaceVariant.color,
    ),
  ),

  // Drawer Theme
  drawerTheme: DrawerThemeData(
    backgroundColor: EnumColors.background.color,
    elevation: 8,
    shadowColor: Colors.black.withOpacity(0.1),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(8),
        bottomRight: Radius.circular(8),
      ),
    ),
  ),

  // Bottom Navigation Bar Theme
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: EnumColors.background.color,
    selectedItemColor: EnumColors.primary.color,
    unselectedItemColor: EnumColors.onSurfaceVariant.color,
    elevation: 8,
  ),

  // Divider Theme
  dividerTheme: DividerThemeData(
    color: EnumColors.outline.color,
    thickness: 1,
  ),
);
