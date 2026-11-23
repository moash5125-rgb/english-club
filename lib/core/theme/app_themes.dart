import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App theme mode enum representing the 3 primary design systems
enum AppTrackTheme {
  luxuryEmerald,
  kidsArcade,
  youthNeon,
}

/// Sovereign Vernacular: Luxury Emerald Theme Colors (Refined Light Mode)
class LuxuryEmeraldColors {
  static const Color background = Color(0xFFF8FAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFF1F5F9);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color surfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighest = Color(0xFFCBD5E1);
  
  static const Color onSurface = Color(0xFF0F172A);
  static const Color onSurfaceVariant = Color(0xFF475569);
  static const Color inverseSurface = Color(0xFF0F172A);
  static const Color inverseOnSurface = Color(0xFFF8FAFB);

  // Metallic Gold Accents
  static const Color primary = Color(0xFFD97706);
  static const Color accentGold = Color(0xFFD97706);
  static const Color primaryContainer = Color(0xFFF59E0B);
  static const Color primaryFixed = Color(0xFFB45309);
  static const Color primaryFixedDim = Color(0xFF92400E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFD97706);
  static const Color burnishedGold = Color(0xFFB45309);
  static const Color antiqueBronze = Color(0xFF78350F);

  // Secondary Accents (Emerald & Teal)
  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryContainer = Color(0xFFCCFBF1);
  static const Color onSecondary = Color(0xFF042F2E);
  static const Color onSecondaryContainer = Color(0xFF115E59);

  // Outline
  static const Color outline = Color(0xFF94A3B8);
  static const Color outlineVariant = Color(0xFFE2E8F0);

  // Error
  static const Color error = Color(0xFFEF4444);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onError = Color(0xFFFFFFFF);

  // Luxury Gradients
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFBBF24),
      Color(0xFFD97706),
      Color(0xFFB45309),
    ],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFF8FAFC),
      Color(0xFFF1F5F9),
    ],
  );

  static const RadialGradient backgroundRadial = RadialGradient(
    center: Alignment.topCenter,
    radius: 1.2,
    colors: [
      Color(0xFFE6F4F1),
      Color(0xFFF0FDF4),
      Color(0xFFF8FAFB),
    ],
  );
}

/// Whimsical Cosmic Arcade: Kids Arcade Theme Colors (Refined Claymorphic Light Mode)
class KidsArcadeColors {
  static const Color background = Color(0xFFF4F8FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFF1F5F9);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color surfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighest = Color(0xFFCBD5E1);

  static const Color onSurface = Color(0xFF1E293B);
  static const Color onSurfaceVariant = Color(0xFF64748B);

  static const Color primary = Color(0xFFFF9500);
  static const Color primaryContainer = Color(0xFFFFB800);
  static const Color surfaceTint = Color(0xFFFF9500);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryContainer = Color(0xFFD1FAE5);
  static const Color onSecondary = Color(0xFF065F46);

  static const Color tertiary = Color(0xFF8B5CF6);
  static const Color tertiaryContainer = Color(0xFFEDE9FE);
  static const Color onTertiary = Color(0xFF5B21B6);

  static const Color outline = Color(0xFFCBD5E1);
  static const Color outlineVariant = Color(0xFFE2E8F0);
}

/// Cyber-Minimalist Academy: Youth Neon Theme Colors (Clean Light Mode)
class YouthNeonColors {
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFF1F5F9);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color surfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighest = Color(0xFFCBD5E1);

  static const Color onSurface = Color(0xFF0F172A);
  static const Color onSurfaceVariant = Color(0xFF475569);

  // Cyan / Sky
  static const Color primary = Color(0xFF0284C7);
  static const Color primaryContainer = Color(0xFFE0F2FE);
  static const Color surfaceTint = Color(0xFF0284C7);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Amber / Orange
  static const Color secondary = Color(0xFFEA580C);
  static const Color secondaryContainer = Color(0xFFFFEDD5);
  static const Color onSecondary = Color(0xFFFFFFFF);

  // Violet
  static const Color tertiary = Color(0xFF7C3AED);
  static const Color tertiaryContainer = Color(0xFFEDE9FE);
  static const Color onTertiary = Color(0xFFFFFFFF);

  static const Color outline = Color(0xFFCBD5E1);
  static const Color outlineVariant = Color(0xFFE2E8F0);
}

/// Unified App Themes (Pure Light & Eye-friendly)
class AppThemes {
  /// 1. Luxury Emerald Light Theme (Auth, Main Hub, Admin)
  static ThemeData get luxuryEmeraldTheme {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 38,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.8,
        color: LuxuryEmeraldColors.onSurface,
      ),
      headlineLarge: GoogleFonts.playfairDisplay(
        fontSize: 30,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.48,
        color: LuxuryEmeraldColors.onSurface,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: LuxuryEmeraldColors.onSurface,
      ),
      headlineSmall: GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: LuxuryEmeraldColors.onSurface,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.16,
        color: LuxuryEmeraldColors.onSurface,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: LuxuryEmeraldColors.onSurface,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.14,
        color: LuxuryEmeraldColors.onSurfaceVariant,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.96,
        color: LuxuryEmeraldColors.primary,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: LuxuryEmeraldColors.secondary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: LuxuryEmeraldColors.background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: LuxuryEmeraldColors.primary,
        onPrimary: LuxuryEmeraldColors.onPrimary,
        primaryContainer: LuxuryEmeraldColors.primaryContainer,
        onPrimaryContainer: Colors.white,
        secondary: LuxuryEmeraldColors.secondary,
        onSecondary: LuxuryEmeraldColors.onSecondary,
        secondaryContainer: LuxuryEmeraldColors.secondaryContainer,
        onSecondaryContainer: LuxuryEmeraldColors.onSecondaryContainer,
        surface: LuxuryEmeraldColors.surface,
        onSurface: LuxuryEmeraldColors.onSurface,
        surfaceContainerHighest: LuxuryEmeraldColors.surfaceContainerHighest,
        surfaceContainerHigh: LuxuryEmeraldColors.surfaceContainerHigh,
        surfaceContainer: LuxuryEmeraldColors.surfaceContainer,
        surfaceContainerLow: LuxuryEmeraldColors.surfaceContainerLow,
        surfaceContainerLowest: LuxuryEmeraldColors.surfaceContainerLowest,
        error: LuxuryEmeraldColors.error,
        onError: LuxuryEmeraldColors.onError,
        outline: LuxuryEmeraldColors.outline,
        outlineVariant: LuxuryEmeraldColors.outlineVariant,
      ),
      textTheme: textTheme,
    );
  }

  /// 2. Kids Arcade Theme (Vibrant & Cheerful Light)
  static ThemeData get kidsArcadeTheme {
    final textTheme = GoogleFonts.nunitoSansTextTheme().copyWith(
      headlineLarge: GoogleFonts.fredoka(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: KidsArcadeColors.onSurface,
      ),
      headlineMedium: GoogleFonts.fredoka(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: KidsArcadeColors.onSurface,
      ),
      titleMedium: GoogleFonts.fredoka(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: KidsArcadeColors.primary,
      ),
      bodyLarge: GoogleFonts.fredoka(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: KidsArcadeColors.onSurface,
      ),
      bodyMedium: GoogleFonts.nunitoSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: KidsArcadeColors.onSurfaceVariant,
      ),
      labelMedium: GoogleFonts.fredoka(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: KidsArcadeColors.primary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: KidsArcadeColors.background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: KidsArcadeColors.primary,
        onPrimary: KidsArcadeColors.onPrimary,
        primaryContainer: KidsArcadeColors.primaryContainer,
        onPrimaryContainer: Colors.white,
        secondary: KidsArcadeColors.secondary,
        onSecondary: KidsArcadeColors.onSecondary,
        secondaryContainer: KidsArcadeColors.secondaryContainer,
        onSecondaryContainer: Color(0xFF065F46),
        tertiary: KidsArcadeColors.tertiary,
        onTertiary: KidsArcadeColors.onTertiary,
        tertiaryContainer: KidsArcadeColors.tertiaryContainer,
        onTertiaryContainer: Color(0xFF5B21B6),
        surface: KidsArcadeColors.surface,
        onSurface: KidsArcadeColors.onSurface,
        surfaceContainerHighest: KidsArcadeColors.surfaceContainerHighest,
        surfaceContainerHigh: KidsArcadeColors.surfaceContainerHigh,
        surfaceContainer: KidsArcadeColors.surfaceContainer,
        surfaceContainerLow: KidsArcadeColors.surfaceContainerLow,
        surfaceContainerLowest: KidsArcadeColors.surfaceContainerLowest,
        error: Color(0xFFEF4444),
        onError: Colors.white,
        outline: KidsArcadeColors.outline,
        outlineVariant: KidsArcadeColors.outlineVariant,
      ),
      textTheme: textTheme,
    );
  }

  /// 3. Youth Neon Light Theme
  static ThemeData get youthNeonTheme {
    final textTheme = GoogleFonts.interTextTheme().copyWith(
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.64,
        color: YouthNeonColors.onSurface,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: YouthNeonColors.onSurface,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: YouthNeonColors.primary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: YouthNeonColors.onSurface,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: YouthNeonColors.onSurfaceVariant,
      ),
      labelMedium: GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.52,
        color: YouthNeonColors.primary,
      ),
      labelSmall: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.88,
        color: YouthNeonColors.secondary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: YouthNeonColors.background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: YouthNeonColors.primary,
        onPrimary: YouthNeonColors.onPrimary,
        primaryContainer: YouthNeonColors.primaryContainer,
        onPrimaryContainer: Color(0xFF0284C7),
        secondary: YouthNeonColors.secondary,
        onSecondary: YouthNeonColors.onSecondary,
        secondaryContainer: YouthNeonColors.secondaryContainer,
        onSecondaryContainer: Color(0xFFEA580C),
        tertiary: YouthNeonColors.tertiary,
        onTertiary: YouthNeonColors.onTertiary,
        tertiaryContainer: YouthNeonColors.tertiaryContainer,
        onTertiaryContainer: Color(0xFF7C3AED),
        surface: YouthNeonColors.surface,
        onSurface: YouthNeonColors.onSurface,
        surfaceContainerHighest: YouthNeonColors.surfaceContainerHighest,
        surfaceContainerHigh: YouthNeonColors.surfaceContainerHigh,
        surfaceContainer: YouthNeonColors.surfaceContainer,
        surfaceContainerLow: YouthNeonColors.surfaceContainerLow,
        surfaceContainerLowest: YouthNeonColors.surfaceContainerLowest,
        error: Color(0xFFEF4444),
        onError: Colors.white,
        outline: YouthNeonColors.outline,
        outlineVariant: YouthNeonColors.outlineVariant,
      ),
      textTheme: textTheme,
    );
  }
}
