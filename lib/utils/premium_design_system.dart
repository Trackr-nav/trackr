// Trackr — design tokens.
// Brand colors are const. Surface/text colors are mutable statics updated by
// PremiumColors._apply(isDark) which is called from MaterialApp.builder.
// Because PremiumTextStyles are getters (not cached finals), they re-read the
// current mutable values on every build — full light/dark support with zero
// changes needed in any screen file.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ===== COLORS =====
class PremiumColors {
  // ── Brand (never change) ─────────────────────────────────────────────────
  static const Color primary     = Color(0xFFFF2D6E);
  static const Color primaryDeep = Color(0xFFE60060);
  static const Color lime        = Color(0xFFC2F03C);
  static const Color limeInk     = Color(0xFF19230A);
  static const Color ember       = Color(0xFFE0371C);
  static const Color success     = Color(0xFF2FB37A);
  static const Color interactive = Color(0xFFFF6A9C);
  static const Color warning     = ember;

  // Back-compat aliases
  static const Color gold   = primary;
  static const Color accent = primary;
  static const Color danger = ember;

  // Brand gradient
  static const LinearGradient markGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lime, primary],
  );

  // ── Surfaces (mutable — updated by _apply) ───────────────────────────────
  // Dark defaults (matches prototype dark theme exactly)
  static Color background          = const Color(0xFF0B0B0C);
  static Color backgroundSecondary = const Color(0xFF100F11);
  static Color surface             = const Color(0xFF161618);
  static Color card                = const Color(0xFF1C1C1F);
  static Color cardElevated        = const Color(0xFF232327);
  static Color line                = const Color(0xFF2A2A2E);
  static Color lineSoft            = const Color(0x12FFFFFF); // rgba(255,255,255,0.07)

  // ── Text (mutable) ───────────────────────────────────────────────────────
  static Color textPrimary   = const Color(0xFFF4F4F1);
  static Color textSecondary = const Color(0xFFA6A6AC);
  static Color textMuted     = const Color(0xFF6E6E76);

  // ── Theme application ────────────────────────────────────────────────────
  // Called from MaterialApp.builder before the widget tree builds.
  static void apply(bool dark) {
    if (dark) {
      background          = const Color(0xFF0B0B0C);
      backgroundSecondary = const Color(0xFF100F11);
      surface             = const Color(0xFF161618);
      card                = const Color(0xFF1C1C1F);
      cardElevated        = const Color(0xFF232327);
      line                = const Color(0xFF2A2A2E);
      lineSoft            = const Color(0x12FFFFFF);
      textPrimary         = const Color(0xFFF4F4F1);
      textSecondary       = const Color(0xFFA6A6AC);
      textMuted           = const Color(0xFF6E6E76);
    } else {
      // Light values from Trackr prototype CSS [data-theme="light"]
      background          = const Color(0xFFFBFAF7);
      backgroundSecondary = const Color(0xFFF4F2EC);
      surface             = const Color(0xFFFFFFFF);
      card                = const Color(0xFFFFFFFF);
      cardElevated        = const Color(0xFFF5F3EE);
      line                = const Color(0xFFE6E3DB);
      lineSoft            = const Color(0x12141416); // rgba(20,20,22,0.07)
      textPrimary         = const Color(0xFF15161A);
      textSecondary       = const Color(0xFF585A62);
      textMuted           = const Color(0xFF8C8E96);
    }
  }
}

// Back-compat typedef
typedef TrackrColors = PremiumColors;

// ===== TYPOGRAPHY =====
// All styles are GETTERS (not static finals) so they re-read the current
// PremiumColors.textPrimary on every call. Zero screen changes needed for
// full dark/light text color support.
class PremiumTextStyles {
  static TextStyle _display(double s, FontWeight w) => GoogleFonts.spaceGrotesk(
        fontSize: s,
        fontWeight: w,
        letterSpacing: s * -0.02,
        height: 1.05,
        color: PremiumColors.textPrimary,
      );

  static TextStyle _ui(double s, FontWeight w) => GoogleFonts.hankenGrotesk(
        fontSize: s,
        fontWeight: w,
        height: 1.45,
        color: PremiumColors.textPrimary,
      );

  static TextStyle get displayLarge   => _display(40, FontWeight.w600);
  static TextStyle get displayMedium  => _display(34, FontWeight.w600);
  static TextStyle get displaySmall   => _display(26, FontWeight.w600);
  static TextStyle get headlineMedium => _display(22, FontWeight.w600);
  static TextStyle get headlineSmall  => _display(20, FontWeight.w600);
  static TextStyle get titleLarge     => _display(20, FontWeight.w600);
  static TextStyle get titleMedium    => _ui(15, FontWeight.w600);
  static TextStyle get titleSmall     => _ui(13.5, FontWeight.w600);
  static TextStyle get bodyLarge      => _ui(16, FontWeight.w400);
  static TextStyle get bodyMedium     => _ui(14, FontWeight.w400);
  static TextStyle get bodySmall      => _ui(12.5, FontWeight.w400);
  static TextStyle get labelLarge     => _ui(14, FontWeight.w600);
  static TextStyle get labelMedium    => _ui(12.5, FontWeight.w600);
  static TextStyle get labelSmall     => _ui(11, FontWeight.w600);

  // Monospace — plates, VINs, coordinates
  static TextStyle mono(double s, {Color? color, FontWeight? weight}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: s,
        fontWeight: weight ?? FontWeight.w500,
        letterSpacing: 0.02 * s,
        color: color ?? PremiumColors.textSecondary,
      );
}

// ===== SPACING / RADIUS / MOTION =====
class PremiumSpacing {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32, xxxl = 40;
}

class PremiumRadius {
  static const double xs = 8, sm = 12, md = 16, lg = 22, xl = 28, pill = 999;
}

class PremiumAnimations {
  static const Duration fast   = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow   = Duration(milliseconds: 520);
  static const Curve ease      = Cubic(0.22, 1, 0.36, 1);
}

// ===== EFFECTS =====
class PremiumEffects {
  // card() uses PremiumColors.card and lineSoft — both mutable, auto-adapt.
  static BoxDecoration card({double radius = PremiumRadius.lg, Color? color}) =>
      BoxDecoration(
        color: color ?? PremiumColors.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: PremiumColors.lineSoft),
      );

  static BoxDecoration glowingCard({
    Color glowColor = PremiumColors.primary,
    double intensity = 0.35,
    double borderRadius = PremiumRadius.lg,
  }) =>
      BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: glowColor.withValues(alpha: 0.30)),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: intensity),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      );

  // glassMorphism is always used on top of the map — keep dark.
  static BoxDecoration glassMorphism({double borderRadius = PremiumRadius.md}) =>
      BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      );
}

// ===== HAPTICS =====
class PremiumHaptics {
  static void light()     => HapticFeedback.lightImpact();
  static void medium()    => HapticFeedback.mediumImpact();
  static void selection() => HapticFeedback.selectionClick();
}

// ===== THEME =====
class TrackrTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0B0C),
        canvasColor: const Color(0xFF0B0B0C),
        cardColor: const Color(0xFF1C1C1F),
        colorScheme: const ColorScheme.dark(
          primary: PremiumColors.primary,
          secondary: PremiumColors.lime,
          surface: Color(0xFF161618),
          error: PremiumColors.ember,
        ),
        textTheme: GoogleFonts.hankenGroteskTextTheme(ThemeData.dark().textTheme)
            .apply(
              bodyColor: const Color(0xFFF4F4F1),
              displayColor: const Color(0xFFF4F4F1),
            ),
        iconTheme: const IconThemeData(color: Color(0xFFF4F4F1)),
        sliderTheme: SliderThemeData(
          activeTrackColor: PremiumColors.primary,
          inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
          thumbColor: PremiumColors.primary,
          overlayColor: PremiumColors.primary.withValues(alpha: 0.18),
          trackHeight: 4,
        ),
      );

  // Light mode — prototype CSS [data-theme="light"] values
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFBFAF7),
        canvasColor: const Color(0xFFFBFAF7),
        cardColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: PremiumColors.primary,
          secondary: PremiumColors.lime,
          surface: Colors.white,
          error: PremiumColors.ember,
          onSurface: Color(0xFF15161A),
        ),
        textTheme: GoogleFonts.hankenGroteskTextTheme(ThemeData.light().textTheme)
            .apply(
              bodyColor: const Color(0xFF15161A),
              displayColor: const Color(0xFF15161A),
            ),
        iconTheme: const IconThemeData(color: Color(0xFF15161A)),
        sliderTheme: SliderThemeData(
          activeTrackColor: PremiumColors.primary,
          inactiveTrackColor: Colors.black.withValues(alpha: 0.12),
          thumbColor: PremiumColors.primary,
          overlayColor: PremiumColors.primary.withValues(alpha: 0.18),
          trackHeight: 4,
        ),
        dividerColor: const Color(0xFFE6E3DB),
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
        bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white),
      );
}

class PremiumThemes {
  static ThemeData buildDarkTheme()  => TrackrTheme.dark;
  static ThemeData buildLightTheme() => TrackrTheme.light;
}
