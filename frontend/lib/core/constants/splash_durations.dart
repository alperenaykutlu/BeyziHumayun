abstract final class SplashDurations {
  static const total = Duration(milliseconds: 6300);
  static const reducedTotal = Duration(milliseconds: 2200);
  static const revealStart = 200;
  static const revealEnd = 1600;
  static const dimStart = 1000;
  static const dimEnd = 1900;
  static const settleStart = 1400;
  static const settleEnd = 2100;
  static const titleStart = 1900;
  static const titleEnd = 2600;
  static const wipeStart = 3200;
  static const wipeEnd = 4800;
  static const phaseTwoStart = 5000;
  static const phaseTwoEnd = 5900;
  static const reducedRevealEnd = 300;
  static const reducedFadeStart = 1100;
  static const reducedFadeEnd = 1400;
  static const reducedPhaseTwoEnd = 1800;
}

abstract final class SplashConstants {
  static const wipeBandCount = 4;
}

abstract final class SplashDimensions {
  static const logoWidthFraction = 0.72;
  static const logoMaxWidth = 480.0;
  static const titleSize = 32.0;
  static const titleOffset = 10.0;
  static const artWidth = 1080.0;
  static const artHeight = 1920.0;
}
