import 'package:flutter/material.dart';

enum EnumColors {
  // Primary Colors - Modern Blue Palette
  primary(Color(0xFF1565C0)), // Deep Blue
  primaryLight(Color(0xFF5E92F3)), // Light Blue
  primaryDark(Color(0xFF003C8F)), // Dark Blue

  // Secondary Colors - Complementary Teal
  secondary(Color(0xFF00695C)), // Teal
  secondaryLight(Color(0xFF439889)), // Light Teal
  secondaryDark(Color(0xFF003D33)), // Dark Teal

  // Accent Colors
  accent(Color(0xFFFF7043)), // Warm Orange
  accentLight(Color(0xFFFFA270)), // Light Orange

  // Success/Error Colors
  success(Color(0xFF2E7D32)), // Green
  warning(Color(0xFFED6C02)), // Orange
  error(Color(0xFFD32F2F)), // Red

  // Neutral Colors
  surface(Color(0xFFFAFAFA)), // Light Gray
  surfaceVariant(Color(0xFFF5F5F5)), // Very Light Gray
  outline(Color(0xFFE0E0E0)), // Border Gray
  onSurface(Color(0xFF212121)), // Dark Gray
  onSurfaceVariant(Color(0xFF757575)), // Medium Gray

  // Background Colors
  background(Color(0xFFFFFFFF)), // White
  backgroundDark(Color(0xFF121212)), // Dark Background

  // Legacy colors (kept for backward compatibility)
  uranianBlue(Color(0xFFB5E2FA)),
  darkBlue(Color(0xFF485696)),
  vanila(Color(0xFFEDDEA4)),
  platinum(Color(0xFFE7E7E7)),
  atomicTangerine(Color(0xFFF7A072)),
  moonstone(Color(0xFF0FA3B1)),
  babyPowder(Color(0xFFF9F7F3)),
  goldenGateBridge(Color(0xFFF24C00)),
  celadon(Color(0xFFA7D49B));

  final Color color;
  const EnumColors(this.color);
}
