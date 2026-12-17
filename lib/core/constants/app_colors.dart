import 'package:flutter/material.dart';

/// Warm Storybook palette (see DESIGN.md).
/// Capped at 3 core colors (Teal, Sky, Berry) + 1 deliberate accent (Honey)
/// over a calm Warm Cream canvas. Every text/background pair meets WCAG AA.
class AppColors {
  // Neutrals (Warm Paper Canvas & Deep Ink)
  static const Color canvasCream = Color(0xFFFFFDF7);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color surfaceSand = Color(0xFFF6F0E2);
  static const Color borderWarm = Color(0xFFE8DFCD);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMedium = Color(0xFF475569);

  // Core 1: Storybook Teal (Nature & Learning) - 5.4:1 with white text
  static const Color storybookTeal = Color(0xFF0F766E);
  static const Color storybookTealSoft = Color(0xFFE6F5F3);
  static const Color storybookTealBorder = Color(0xFF81CFC6);

  // Core 2: Daylight Sky (Vehicles & Exploration) - 6.0:1 with white text
  static const Color daylightSky = Color(0xFF0369A1);
  static const Color daylightSkySoft = Color(0xFFE8F4FD);
  static const Color daylightSkyBorder = Color(0xFF93C5FD);

  // Core 3: Story Berry (Stories, Cartoons & Emotions) - 6.5:1 with white text
  static const Color storyBerry = Color(0xFFBE123C);
  static const Color storyBerrySoft = Color(0xFFFFF0F3);
  static const Color storyBerryBorder = Color(0xFFFDA4AF);

  // Deliberate Accent: Sunny Honey (Focus & Primary Action)
  // Pair with cocoaInk (#451A03, 9.5:1) or honeyInk (#78350F, 7.8:1 on honeySoft)
  static const Color honeyAccent = Color(0xFFFBBF24);
  static const Color honeyStrong = Color(0xFFF59E0B);
  static const Color honeySoft = Color(0xFFFEF3C7);
  static const Color honeyBorder = Color(0xFFF3D27A);
  static const Color honeyInk = Color(0xFF78350F);
  static const Color cocoaInk = Color(0xFF451A03);

  // Semantic Support (Reading Module) - 6.9:1 with white text
  static const Color plumInk = Color(0xFF7E22CE);
  static const Color plumSoft = Color(0xFFF5EEFE);
  static const Color plumBorder = Color(0xFFD8B4FE);

  // Backward-compatible aliases (harmonized for WCAG AA across existing screens)
  static const Color primarySky = daylightSky;
  static const Color skyLight = Color(0xFF93C5FD);
  static const Color grassGreen = Color(0xFF86EFAC);
  static const Color sunnyYellow = honeyAccent;
  static const Color warmAmber = honeyStrong;
  static const Color coralOrange = Color(0xFFEA580C);
  static const Color coralRed = storyBerry;
  static const Color softPink = Color(0xFFDB2777);
  static const Color playfulPurple = plumInk;
  static const Color emeraldGreen = storybookTeal;
  static const Color rubyRed = Color(0xFFDC2626);

  // Calm Warm Paper Canvas Gradient (replaces saturated blue-to-mint)
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFDF7),
      Color(0xFFFFFBF0),
      Color(0xFFF7F2E6),
    ],
    stops: [0.0, 0.6, 1.0],
  );

  // Soft Storybook Card Tints
  static const LinearGradient cardAmberGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
  );

  static const LinearGradient cardSkyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0F9FF), Color(0xFFE0F2FE)],
  );

  static const LinearGradient cardGreenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0FDFA), Color(0xFFCCFBF1)],
  );

  static const LinearGradient cardRoseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF1F2), Color(0xFFFFE4E6)],
  );

  static const LinearGradient cardPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFAF5FF), Color(0xFFF3E8FF)],
  );
}
