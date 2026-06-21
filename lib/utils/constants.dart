import 'package:flutter/material.dart';

// API Endpoints (placeholders)
class Api {
  static const String baseUrl = 'https://api.trackr.com';
  static const String login = '/baseUrl/login';
  static const String register = '/baseUrl/register';
  static const String vehicleRegistration = '/baseUrl/vehicle/register';
  static const String vehicleSearch = '/baseUrl/vehicle/search';
}

// Minimalist White & Blueish-Ash Theme
class AppColors {
  // Primary Colors - Sophisticated Blue-Gray
  static const Color primary = Color(0xFF5B7C99); // Soft blue-gray
  static const Color primaryLight = Color(0xFF8FA8C4);
  static const Color primaryDark = Color(0xFF3D5A75);
  
  // Secondary/Accent Colors - Subtle blue tones
  static const Color secondary = Color(0xFF7A8FA3); // Muted blue-gray
  static const Color accent = Color(0xFF6B8FAD); // Refined blue
  
  // Background Colors - Clean whites with subtle tints
  static const Color background = Color(0xFFFCFCFC); // Pure white background
  static const Color surface = Color(0xFFFFFFFF); // Pure white surface
  static const Color surfaceVariant = Color(0xFFF8F9FA); // Barely-there gray
  static const Color glassBackground = Color(0xFFFAFBFC); // Glass effect base
  static const Color darkBackground = Color(0xFF1E293B); // Dark background for splash
  
  // Ash tones - Refined neutrals
  static const Color ashLight = Color(0xFFF4F6F8); // Ultra-light ash
  static const Color ashMedium = Color(0xFFE2E8F0); // Medium ash
  static const Color ashDark = Color(0xFF94A3B8); // Sophisticated ash
  
  // Text Colors - High contrast for readability
  static const Color textPrimary = Color(0xFF1E293B); // Deep slate
  static const Color textSecondary = Color(0xFF64748B); // Medium slate
  static const Color textTertiary = Color(0xFF94A3B8); // Light slate
  static const Color textOnPrimary = Colors.white;
  
  // Status Colors - Refined and professional
  static const Color success = Color(0xFF10B981); // Modern green
  static const Color warning = Color(0xFFEAB308); // Refined yellow
  static const Color error = Color(0xFFEF4444); // Clean red
  static const Color info = Color(0xFF3B82F6); // Modern blue
  
  // Interactive Colors - Sophisticated interactions
  static const Color buttonPrimary = Color(0xFF5B7C99);
  static const Color buttonSecondary = Color(0xFFF1F5F9);
  static const Color buttonDisabled = Color(0xFFCBD5E1);
  
  // Glass and elevation effects
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color glassCard = Color(0xFFFEFEFE); // Glass card background
  static const Color divider = Color(0xFFE2E8F0);
  static const Color shadow = Color(0x08000000); // Very subtle shadow
  static const Color glassShadow = Color(0x04000000); // Glass effect shadow
}

// Typography System
class AppTextStyles {
  static const String fontFamily = 'Roboto';
  
  // Headings
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );
  
  static const TextStyle h2 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.25,
  );
  
  static const TextStyle h3 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle h4 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  // Body text
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.4,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.4,
  );
  
  // Labels and buttons
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  
  // Legacy support
  static const TextStyle heading = h3;
  static const TextStyle body = bodyLarge;
  static const TextStyle secondary = bodySmall;
}

// Spacing System
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

// Border Radius
class AppRadius {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double round = 999.0;
}

// Elevation - Minimalist approach
class AppElevation {
  static const double none = 0.0;
  static const double subtle = 1.0;
  static const double sm = 2.0;
  static const double md = 4.0;
  static const double lg = 6.0;
  static const double xl = 8.0;
}

// Animation Durations
class AppAnimations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
}

// Glass Effect Utilities
class GlassEffect {
  static BoxDecoration glassMorphism({
    Color? color,
    double borderRadius = 16.0,
    double borderWidth = 0.5,
  }) {
    return BoxDecoration(
      color: (color ?? AppColors.glassCard).withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: AppColors.divider.withValues(alpha: 0.2),
        width: borderWidth,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.glassShadow,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.6),
          blurRadius: 1,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }
  
  static BoxDecoration softCard({
    Color? color,
    double borderRadius = 20.0,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 8,
          offset: const Offset(0, 2),
          spreadRadius: 0,
        ),
      ],
    );
  }
}