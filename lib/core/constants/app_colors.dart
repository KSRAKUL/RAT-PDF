import 'package:flutter/material.dart';

/// Accent colours the user can choose from.
enum AppAccent {
  ratRed('Red', Color(0xFFC5161D)),
  blue('Blue', Color(0xFF1D5FBF)),
  green('Green', Color(0xFF1B7A4B)),
  violet('Violet', Color(0xFF6A3FC4)),
  graphite('Graphite', Color(0xFF3C4856));

  const AppAccent(this.label, this.color);

  final String label;
  final Color color;
}

/// Neutral colours, taken from the charcoal and light grey of the logo.
abstract final class AppColors {
  static const white = Color(0xFFFFFFFF);
  static const charcoal = Color(0xFF1F2933);
  static const slate = Color(0xFF5B6776);
  static const line = Color(0xFFE2E6EB);
  static const background = Color(0xFFF6F7F9);

  static const nightBackground = Color(0xFF14181D);
  static const nightSurface = Color(0xFF1E242B);
  static const nightLine = Color(0xFF323A44);

  static const success = Color(0xFF2A9D66);
}
