import 'package:flutter/material.dart';

class AppTokens {
  AppTokens._();
  static const navy = Color(0xFF181D38);
  static const turquoise = Color(0xFF06BBCC);
  static const blue = Color(0xFF1371B8);
  static const indigo = Color(0xFF2B296A);
  static const yellow = Color(0xFFFFF200);
  static const beige = Color(0xFFEAE4D6);
  static const surface = Color(0xFFFFFFFF);
  static const onAccent = Color(0xFF181D38);
  static const skeletonBase = Color(0xFFEAE4D6);
  static const skeletonHighlight = Color(0xFFF5F1E8);

  static const statusSubmitted = blue;
  static const statusUnderReview = indigo;
  static const statusAssigned = turquoise;
  static const statusInProgress = yellow;
  static const statusResolved = Color(0xFF2E7D5B);
  static const statusRejected = Color(0xFFB3261E);
  static const statusReturned = Color(0xFFC77700);

  static const radiusXs = 8.0;
  static const radiusSm = 12.0;
  static const radiusMd = 16.0;
  static const radiusLg = 24.0;
  static const pill = 999.0;
  static const s4 = 4.0, s8 = 8.0, s12 = 12.0, s16 = 16.0, s24 = 24.0, s32 = 32.0;
  static const cardShadow = [BoxShadow(color: Color(0x14181D38), blurRadius: 24, offset: Offset(0, 8))];

  static Color statusColor(String? status) {
    switch (status) {
      case 'Submitted':
        return statusSubmitted;
      case 'UnderReview':
        return statusUnderReview;
      case 'Assigned':
        return statusAssigned;
      case 'InProgress':
        return statusInProgress;
      case 'Resolved':
        return statusResolved;
      case 'Rejected':
        return statusRejected;
      case 'ReturnedToReporter':
        return statusReturned;
      default:
        return blue;
    }
  }
}

class AppMotion {
  AppMotion._();
  static Duration d(BuildContext c, int ms) =>
      MediaQuery.of(c).disableAnimations ? Duration.zero : Duration(milliseconds: ms);
  static const page = 240,
      pageReverse = 180,
      tab = 160,
      stagger = 40,
      list = 200,
      shimmer = 1200,
      press = 120,
      chip = 180,
      snack = 200,
      expand = 220;
  static const easeOut = Curves.easeOutCubic, easeIn = Curves.easeInCubic, ease = Curves.easeOut;
}
