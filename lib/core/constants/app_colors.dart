// ================================
// lib/core/constants/app_colors.dart
// ================================
import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (changed to Red theme)
  static const Color primaryGreen = Color(0xFFE53E3E);        // Main red (was green)
  static const Color primaryGreenDark = Color(0xFFC53030);    // Dark red (was dark green)
  static const Color primaryGreenLight = Color(0xFFFED7D7);   // Light red (was light green)

  // Alternative red naming (you can use either)
  static const Color primaryRed = Color(0xFFE53E3E);
  static const Color primaryRedDark = Color(0xFFC53030);
  static const Color primaryRedLight = Color(0xFFFED7D7);

  // Neutral Colors
  static const Color neutralWhite = Color(0xFFFFFFFF);
  static const Color neutralGrey90 = Color(0xFF1A1A1A);
  static const Color neutralGrey60 = Color(0xFF666666);
  static const Color neutralGrey30 = Color(0xFFE0E0E0);
  static const Color neutralGrey10 = Color(0xFFF5F5F5);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);             // Keep green for success
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Background
  static const Color background = neutralWhite;
  static const Color cardBackground = neutralWhite;
  static const Color divider = neutralGrey30;

  // Shadow
  static const Color shadow = Color(0x1A000000);
}