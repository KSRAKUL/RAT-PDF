import 'package:flutter/material.dart';

/// ProScan-inspired color palette — periwinkle blue primary
class AppColors {
  AppColors._();

  // ───── Primary Palette ─────
  static const Color primary = Color(0xFF4F46E5);       // Indigo-600
  static const Color primaryDark = Color(0xFF3730A3);    // Indigo-800
  static const Color primaryLight = Color(0xFF818CF8);   // Indigo-400
  static const Color primarySeed = Color(0xFF6366F1);    // Indigo-500

  // ───── Accent ─────
  static const Color accent = Color(0xFF6C63FF);         // Periwinkle
  static const Color accentLight = Color(0xFFA5B4FC);    // Light periwinkle
  static const Color accentSoft = Color(0xFFEEF2FF);     // Indigo-50

  // ───── Surface Colors ─────
  static const Color surfaceLight = Color(0xFFF8FAFC);   // Slate-50
  static const Color surfaceDark = Color(0xFF0F0F1A);    // Near-black
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1A1A2E);

  // ───── Text Colors ─────
  static const Color textPrimary = Color(0xFF1E293B);    // Slate-800
  static const Color textSecondary = Color(0xFF64748B);  // Slate-500
  static const Color textTertiary = Color(0xFF94A3B8);   // Slate-400
  static const Color textOnDark = Color(0xFFF1F5F9);     // Slate-100
  static const Color textOnDarkSec = Color(0xFF94A3B8);  // Slate-400

  // ───── Semantic ─────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ───── Quick-Action Icon Backgrounds (soft pastels) ─────
  static const Color iconBgBlue = Color(0xFFDBEAFE);     // blue-100
  static const Color iconBgPurple = Color(0xFFEDE9FE);   // violet-100
  static const Color iconBgPink = Color(0xFFFCE7F3);     // pink-100
  static const Color iconBgGreen = Color(0xFFDCFCE7);    // green-100
  static const Color iconBgOrange = Color(0xFFFFF7ED);   // orange-50
  static const Color iconBgTeal = Color(0xFFCCFBF1);     // teal-100
  static const Color iconBgRose = Color(0xFFFFE4E6);     // rose-100
  static const Color iconBgSlate = Color(0xFFF1F5F9);    // slate-100

  // ───── Quick-Action Icon Foregrounds ─────
  static const Color iconFgBlue = Color(0xFF3B82F6);
  static const Color iconFgPurple = Color(0xFF8B5CF6);
  static const Color iconFgPink = Color(0xFFEC4899);
  static const Color iconFgGreen = Color(0xFF22C55E);
  static const Color iconFgOrange = Color(0xFFF97316);
  static const Color iconFgTeal = Color(0xFF14B8A6);
  static const Color iconFgRose = Color(0xFFF43F5E);
  static const Color iconFgSlate = Color(0xFF64748B);
  static const Color iconFgRed = Color(0xFFEF4444);      // Red-500
  static const Color iconFgIndigo = Color(0xFF4F46E5);    // Indigo-600

  // ───── Scanner ─────
  static const Color scannerBg = Color(0xFF0F0F1A);
  static const Color scannerMarker = Color(0xFF6C63FF);
  static const Color scannerToolbar = Color(0xFF1A1A2E);

  // ───── Borders & Dividers ─────
  static const Color borderLight = Color(0xFFE2E8F0);    // Slate-200
  static const Color borderDark = Color(0xFF334155);      // Slate-700
  static const Color dividerLight = Color(0xFFF1F5F9);
  static const Color dividerDark = Color(0xFF1E293B);
}
