import 'package:flutter/material.dart';

class AppColors {
  // Primary cat theme colors
  static const Color primaryCream = Color(0xFFFAF7F0);
  static const Color lightGray = Color(0xFFE8E8E8);
  static const Color softBlue = Color(0xFFB8D4E3);
  static const Color paleYellow = Color(0xFFFFF5CC);
  
  // Playful colors
  static const Color brightBlue = Color(0xFF4A90E2);
  static const Color catOrange = Color(0xFFFF8C42);
  static const Color warmWhite = Color(0xFFFFFFFE);
  
  // Cat-inspired colors
  static const Color tabbyGray = Color(0xFF8B8680);
  static const Color darkGray = Color(0xFF4A4A4A);
  static const Color tuxedoBlack = Color(0xFF2C2C2C);
  static const Color tortieOrange = Color(0xFFD2691E);
  
  // Earthy tones
  static const Color warmBrown = Color(0xFFD2B48C);
  static const Color mutedGreen = Color(0xFF9CAF88);
  
  // Priority colors
  static const Color highPriority = Color(0xFFFF6B6B);
  static const Color mediumPriority = Color(0xFFFFE66D);
  static const Color lowPriority = Color(0xFF4ECDC4);
  
  // Status colors
  static const Color completedGreen = Color(0xFF51CF66);
  static const Color inProgressBlue = Color(0xFF339AF0);
  static const Color pendingGray = Color(0xFF868E96);
  
  // Background and surface colors
  static const Color background = primaryCream;
  static const Color surface = warmWhite;
  static const Color cardBackground = Color(0xFFF8F9FA);
  
  // Text colors
  static const Color primaryText = Color(0xFF2D3436);
  static const Color secondaryText = Color(0xFF636E72);
  static const Color hintText = Color(0xFFB2BEC3);
  
  // Dark Mode Colors (NEW FEATURE!)
  static const Color darkBackground = Color(0xFF1A1A1A);
  static const Color darkSurface = Color(0xFF2D2D2D);
  static const Color darkCardBackground = Color(0xFF353535);
  static const Color darkPrimaryText = Color(0xFFE0E0E0);
  static const Color darkSecondaryText = Color(0xFFB0B0B0);
  static const Color darkHintText = Color(0xFF757575);
  
  // Accent colors for different categories
  static const List<Color> categoryColors = [
    softBlue,
    paleYellow,
    mutedGreen,
    catOrange,
    warmBrown,
    tabbyGray,
  ];
}

class AppGradients {
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.primaryCream, AppColors.lightGray],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [AppColors.warmWhite, AppColors.cardBackground],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [AppColors.brightBlue, AppColors.softBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Dark Mode Gradients (NEW FEATURE!)
  static const LinearGradient darkPrimaryGradient = LinearGradient(
    colors: [AppColors.darkBackground, AppColors.darkSurface],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [AppColors.darkSurface, AppColors.darkCardBackground],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
} 