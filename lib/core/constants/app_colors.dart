import 'package:flutter/material.dart';

/// Centralized color palette for the ChiliVision app.
///
/// Designed for high contrast and outdoor readability.
/// All colors are static constants — no instantiation needed.
class AppColors {
  AppColors._(); // Prevent instantiation

  // ── Brand ──────────────────────────────────────────────
  /// Primary brand green (Green 900) — used for active nav items,
  /// primary actions, and accent highlights.
  static const Color primary = Color(0xFF1B5E20);

  /// Lighter variant for subtle highlights.
  static const Color primaryLight = Color(0xFF4C8C4A);

  // ── Surfaces ───────────────────────────────────────────
  /// Scaffold / page background — soft neutral grey.
  static const Color scaffoldBg = Color(0xFFF5F5F5);

  /// AppBar and BottomNavigationBar background — clean white.
  static const Color surface = Color(0xFFFFFFFF);

  // ── Text ───────────────────────────────────────────────
  /// Primary text — maximum contrast for sunlight readability.
  static const Color textPrimary = Color(0xFF212121);

  /// Secondary / body text — slightly muted.
  static const Color textSecondary = Color(0xFF757575);

  // ── Navigation ─────────────────────────────────────────
  /// Active icon & label in bottom nav.
  static const Color navActive = primary;

  /// Inactive icon & label in bottom nav.
  static const Color navInactive = Color(0xFF9E9E9E);

  // ── Utilities ──────────────────────────────────────────
  /// Dividers, borders, and subtle separators.
  static const Color divider = Color(0xFFE0E0E0);

  // ── Camera Viewfinder ─────────────────────────────────
  /// Dark gray background for the camera preview container.
  static const Color viewfinderBg = Color(0xFF2C2C2C);

  /// Light gray for the inactive "Mulai Deteksi" button.
  static const Color buttonInactive = Color(0xFFE0E0E0);

  /// Soft red for the active "Berhenti" button.
  static const Color buttonActive = Color(0xFFEF5350);

  /// Dark text on the inactive button.
  static const Color buttonTextDark = Color(0xFF424242);
}
