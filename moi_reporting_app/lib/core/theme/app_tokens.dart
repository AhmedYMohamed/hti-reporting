import 'package:flutter/material.dart';

class AppTokens {
  AppTokens._();

  // Colors
  static const navy900 = Color(0xFF181D38);
  static const indigo700 = Color(0xFF2B296A);
  static const blue600 = Color(0xFF1371B8);
  static const turquoise500 = Color(0xFF06BBCC);
  static const yellow = Color(0xFFFFF200);
  static const beige = Color(0xFFEAE4D6);
  static const bg = Color(0xFFF3F5FA);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE6EAF1);
  static const text = Color(0xFF181D38);
  static const textSecondary = Color(0xFF6F7690);
  static const textDisabled = Color(0xFF9AA1B5);
  static const success = Color(0xFF12A150);
  static const warning = Color(0xFFF5A524);
  static const danger = Color(0xFFE5484D);
  static const iconBoxBg = Color(0xFFE8F6F9);
  static const pendingBg = Color(0xFFEDEFF4);
  static const errorBg = Color(0xFFFDE5E6);
  static const errorFg = Color(0xFFB3282D);
  static const offlineBg = Color(0xFFFFF7C2);
  static const offlineFg = Color(0xFF7A6D00);

  // Gradients
  static const heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [navy900, indigo700],
  );
  static const primaryGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [turquoise500, blue600],
  );

  // Status colors (bg, fg, dot)
  static const statusNewBg = Color(0xFFE3F0FA);
  static const statusNewFg = Color(0xFF0F5E96);
  static const statusNewDot = Color(0xFF1371B8);

  static const statusReviewBg = Color(0xFFFFF7C2);
  static const statusReviewFg = Color(0xFF7A6D00);
  static const statusReviewDot = Color(0xFFF5A524);

  static const statusInProgressBg = Color(0xFFDDF6F9);
  static const statusInProgressFg = Color(0xFF047A86);
  static const statusInProgressDot = Color(0xFF06BBCC);

  static const statusResolvedBg = Color(0xFFDDF5E7);
  static const statusResolvedFg = Color(0xFF0C7A3B);
  static const statusResolvedDot = Color(0xFF12A150);

  static const statusRejectedBg = Color(0xFFFDE5E6);
  static const statusRejectedFg = Color(0xFFB3282D);
  static const statusRejectedDot = Color(0xFFE5484D);

  // Sizes
  static const buttonHeight = 52.0;
  static const ctaHeight = 78.0;
  static const fieldHeight = 54.0;
  static const chipHeight = 36.0;
  static const iconBox = 42.0;
  static const avatar = 44.0;
  static const bottomNav = 84.0;
  static const fab = 56.0;
  static const appBar = 100.0;
  static const touchMin = 44.0;
  static const icon = 24.0;

  // Radius
  static const radiusChip = 18.0;
  static const radiusIcon = 14.0;
  static const radiusField = 16.0;
  static const radiusButton = 16.0;
  static const radiusCard = 20.0;
  static const radiusCardLarge = 22.0;
  static const radiusCta = 24.0;
  static const radiusHero = 32.0;
  static const radiusSheet = 28.0;
  static const pill = 999.0;

  // Spacing
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  // Shadows
  static const floatingShadow = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 30, offset: Offset(0, 10)),
  ];
  static const loginShadow = [
    BoxShadow(color: Color(0x24181D38), blurRadius: 40, offset: Offset(0, 16)),
  ];
  static const primaryBtnShadow = [
    BoxShadow(color: Color(0x4D1371B8), blurRadius: 22, offset: Offset(0, 10)),
  ];
  static const fabShadow = [
    BoxShadow(color: Color(0x661371B8), blurRadius: 20, offset: Offset(0, 10)),
  ];
}

class AppMotion {
  AppMotion._();
  static const instant = 90;
  static const fast = 160;
  static const base = 240;
  static const slow = 380;
  static const hero = 600;
  static const shimmer = 1200;
  static const stagger = 40;

  static Duration d(BuildContext context, int ms) =>
      MediaQuery.of(context).disableAnimations ? Duration.zero : Duration(milliseconds: ms);
}

Color statusFg(String status) {
  switch (status) {
    case 'Submitted':
      return AppTokens.statusNewFg;
    case 'UnderReview':
    case 'ReturnedToReporter':
      return AppTokens.statusReviewFg;
    case 'Assigned':
      return AppTokens.statusNewFg;
    case 'InProgress':
      return AppTokens.statusInProgressFg;
    case 'Resolved':
      return AppTokens.statusResolvedFg;
    case 'Rejected':
      return AppTokens.statusRejectedFg;
    default:
      return AppTokens.textSecondary;
  }
}
