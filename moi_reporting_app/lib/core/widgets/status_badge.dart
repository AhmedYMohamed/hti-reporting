import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final String label;

  const StatusBadge({
    super.key,
    required this.status,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s12, vertical: AppTokens.s4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  (Color, Color) _colors(String s) {
    switch (s) {
      case 'Submitted':
        return (AppTokens.statusNewBg, AppTokens.statusNewFg);
      case 'UnderReview':
        return (AppTokens.statusReviewBg, AppTokens.statusReviewFg);
      case 'Assigned':
      case 'InProgress':
        return (AppTokens.statusInProgressBg, AppTokens.statusInProgressFg);
      case 'Resolved':
        return (AppTokens.statusResolvedBg, AppTokens.statusResolvedFg);
      case 'Rejected':
        return (AppTokens.statusRejectedBg, AppTokens.statusRejectedFg);
      default:
        return (AppTokens.pendingBg, AppTokens.textSecondary);
    }
  }
}
