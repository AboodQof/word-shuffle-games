// App color palette
import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const Color primary = Color(0xFF4C3BCF);
  static const Color primaryLight = Color(0xFF7B6FE0);
  static const Color primaryDark = Color(0xFF2D1F8E);

  // Accent
  static const Color accent = Color(0xFFF5A623);
  static const Color accentLight = Color(0xFFFFD166);

  // Background
  static const Color background = Color(0xFF1A1035);
  static const Color backgroundCard = Color(0xFF2D2050);
  static const Color backgroundCardLight = Color(0xFF3D3060);

  // Surface
  static const Color surface = Color(0xFF251845);

  // Status
  static const Color success = Color(0xFF2ECC71);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);

  // Difficulty colors
  static const Color easy = Color(0xFF2ECC71);
  static const Color medium = Color(0xFFF39C12);
  static const Color hard = Color(0xFFE74C3C);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0A8D0);
  static const Color textHint = Color(0xFF7A6E9A);

  // Tile colors
  static const Color tileActive = Color(0xFF5C4AE0);
  static const Color tileEmpty = Color(0xFF3D3060);
  static const Color tileCorrect = Color(0xFF2ECC71);
  static const Color tilePlaced = Color(0xFF6C5CE7);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1035), Color(0xFF2D1F5E)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4C3BCF), Color(0xFF7B6FE0)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF5A623), Color(0xFFFFD166)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
  );
}
