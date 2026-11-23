import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Joyful, tactile 3D Claymorphic Design System for Kids & Early Learners
class KidsClayTheme {
  // 1. Color Palette (Eye-Friendly, Joyful, Warm)
  static const Color skyTop = Color(0xFF4FC3F7);
  static const Color skyMid = Color(0xFF81D4FA);
  static const Color skyBottom = Color(0xFFD7F2FF);

  static const Color hillsGreen = Color(0xFF66BB6A);
  static const Color hillsLightGreen = Color(0xFF8BC34A);
  static const Color hillsShadowGreen = Color(0xFF388E3C);

  // Warm Cream Card Surfaces (Comfortable, never harsh)
  static const Color cardWarmCream = Color(0xFFFFF8EC);
  static const Color cardBorder = Color(0xFFF2DFC0);
  static const Color cardHighlight = Color(0xFFFFFFFF);

  // Primary Action Green (PLAY / NEXT / DONE)
  static const Color actionGreen = Color(0xFF58CC02);
  static const Color actionGreenHighlight = Color(0xFF7AE024);
  static const Color actionGreenLip = Color(0xFF3F9A00);

  // Speaking & Mascot Orange (TAP & SAY / Streak)
  static const Color speakingOrange = Color(0xFFFF8A3D);
  static const Color speakingOrangeHighlight = Color(0xFFFFA968);
  static const Color speakingOrangeLip = Color(0xFFD95D14);

  // Audio & Secondary Blue (Speaker / Read to Me)
  static const Color audioBlue = Color(0xFF29B6F6);
  static const Color audioBlueHighlight = Color(0xFF67D1FF);
  static const Color audioBlueLip = Color(0xFF0277BD);

  // Phonics & Rewards Purple
  static const Color phonicsPurple = Color(0xFF9B7BFF);
  static const Color phonicsPurpleHighlight = Color(0xFFB89EFF);
  static const Color phonicsPurpleLip = Color(0xFF6C47D9);

  // Treasure Gold (Stars / Coins / Chests)
  static const Color treasureGold = Color(0xFFFFC800);
  static const Color treasureGoldHighlight = Color(0xFFFFDE59);
  static const Color treasureGoldBorder = Color(0xFFE59800);
  static const Color treasureGoldLip = Color(0xFFC77800);

  // Deep Cocoa Text (Warm, clear, never cold/sterile black)
  static const Color textCocoaDark = Color(0xFF3E2723);
  static const Color textCocoaMedium = Color(0xFF5D4037);
  static const Color textCocoaLight = Color(0xFF8D6E63);

  // Gentle Feedback Colors
  static const Color feedbackCorrect = Color(0xFF22C55E);
  static const Color feedbackRetry = Color(0xFFFB923C);

  // Minimum Touch Target
  static const double minTouchTarget = 56.0;
  static const double earlyLearnersTouchTarget = 64.0;

  // Gradients
  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [skyTop, skyMid, skyBottom],
  );

  static const LinearGradient sunnyBackdrop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFE1F5FE),
      Color(0xFFF0FDF4),
      Color(0xFFFFF8EC),
    ],
  );

  static const LinearGradient rainbowTrackGradient = LinearGradient(
    colors: [
      Color(0xFFFF5252),
      Color(0xFFFFB74D),
      Color(0xFFFFEB3B),
      Color(0xFF69F0AE),
      Color(0xFF40C4FF),
      Color(0xFFB388FF),
    ],
  );

  // Typography (Fredoka for Display/Titles, Nunito for Clear Body/Prompts)
  static TextStyle displayLarge({Color color = textCocoaDark}) => GoogleFonts.fredoka(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: color,
  );

  static TextStyle displayMedium({Color color = textCocoaDark}) => GoogleFonts.fredoka(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: color,
  );

  static TextStyle displaySmall({Color color = textCocoaDark}) => GoogleFonts.fredoka(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
  );

  static TextStyle buttonLabel({Color color = Colors.white, double size = 16}) => GoogleFonts.fredoka(
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: color,
  );

  static TextStyle bodyBold({Color color = textCocoaDark, double size = 15}) => GoogleFonts.nunito(
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: color,
  );

  static TextStyle bodyMedium({Color color = textCocoaMedium, double size = 14}) => GoogleFonts.nunito(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: color,
  );

  // Clay Shadow BoxDecorations
  static BoxDecoration clayCardDecoration({
    Color surfaceColor = cardWarmCream,
    Color borderColor = cardBorder,
    double radius = 24.0,
    bool hasActiveGlow = false,
    Color glowColor = treasureGold,
  }) {
    return BoxDecoration(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: hasActiveGlow ? glowColor : borderColor,
        width: hasActiveGlow ? 3.0 : 2.0,
      ),
      boxShadow: [
        if (hasActiveGlow)
          BoxShadow(
            color: glowColor.withValues(alpha: 0.45),
            blurRadius: 16,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        BoxShadow(
          color: const Color(0xFF4A341E).withValues(alpha: 0.12),
          offset: const Offset(0, 6),
          blurRadius: 10,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.8),
          offset: const Offset(0, -2),
          blurRadius: 0,
        ),
      ],
    );
  }
}
