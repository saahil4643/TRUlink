import 'package:flutter/material.dart';

/// Centralized color palette for TRULink following a minimal cybersecurity theme.
abstract final class AppColors {
  static const Color primary = Color(0xFF172554); // Deep Navy Blue
  static const Color accent = Color(0xFF2563EB); // Professional Blue
  static const Color background = Color(0xFFFFFFFF); // White
  static const Color secondaryBackground = Color(0xFFF8FAFC); // Light Grey

  static const Color safe = Color(0xFF16A34A); // Green
  static const Color safeSurface = Color(0xFFF0FDF4);
  static const Color safeBorder = Color(0xFFBBF7D0);

  static const Color threat = Color(0xFFDC2626); // Red
  static const Color threatSurface = Color(0xFFFEF2F2);
  static const Color threatBorder = Color(0xFFFECACA);

  static const Color textPrimary = Color(0xFF0F172A); // Dark Navy
  static const Color textSecondary = Color(0xFF64748B); // Grey

  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);
}
