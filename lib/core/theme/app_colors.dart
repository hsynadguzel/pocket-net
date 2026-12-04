import 'package:material_ui/material_ui.dart';

/// Semantic, high-contrast developer color palette for PocketNet.
abstract final class AppColors {
  // Dark Mode Surface Hierarchy (Default)
  static const Color darkBackground = Color(0xFF0A0E14);
  static const Color darkSurface = Color(0xFF111720);
  static const Color darkSurfaceElevated = Color(0xFF17202C);
  static const Color darkBorder = Color(0xFF263244);
  static const Color darkTextPrimary = Color(0xFFE6EDF3);
  static const Color darkTextSecondary = Color(0xFF8B949E);

  // Light Mode Surface Hierarchy
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEEF2F6);
  static const Color lightBorder = Color(0xFFD0D7DE);
  static const Color lightTextPrimary = Color(0xFF1F2328);
  static const Color lightTextSecondary = Color(0xFF57606A);

  // Brand & Interactive Accents
  static const Color primary = Color(0xFF38BDF8);
  static const Color secondary = Color(0xFF22D3EE);

  // Semantic Diagnostics & HTTP Status Colors
  static const Color success = Color(0xFF34D399);
  static const Color info = Color(0xFF38BDF8);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);

  // HTTP Method Badges
  static const Color methodGet = Color(0xFF34D399);
  static const Color methodPost = Color(0xFFFBBF24);
  static const Color methodPut = Color(0xFF60A5FA);
  static const Color methodPatch = Color(0xFFA78BFA);
  static const Color methodDelete = Color(0xFFF87171);
}
