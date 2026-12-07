import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';
import 'status_badge.dart';

class ReportCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final String statusLabel;
  final Widget icon;
  final bool showStatusBar;
  final VoidCallback? onTap;

  const ReportCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.statusLabel,
    required this.icon,
    this.showStatusBar = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.s12),
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(color: AppTokens.line),
        ),
        child: Row(
          children: [
            if (showStatusBar) ...[
              Container(
                width: AppTokens.s4,
                height: AppTokens.iconBox,
                decoration: BoxDecoration(
                  color: _dotColor(status),
                  borderRadius: BorderRadius.circular(AppTokens.s4),
                ),
              ),
              const SizedBox(width: AppTokens.s8),
            ],
            Container(
              width: AppTokens.iconBox,
              height: AppTokens.iconBox,
              decoration: BoxDecoration(
                color: AppTokens.iconBoxBg,
                borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
              ),
              alignment: Alignment.center,
              child: icon,
            ),
            const SizedBox(width: AppTokens.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.s8),
            StatusBadge(status: status, label: statusLabel),
          ],
        ),
      ),
    );
  }

  Color _dotColor(String s) {
    switch (s) {
      case 'Submitted':
        return AppTokens.statusNewDot;
      case 'UnderReview':
        return AppTokens.statusReviewDot;
      case 'Assigned':
      case 'InProgress':
        return AppTokens.statusInProgressDot;
      case 'Resolved':
        return AppTokens.statusResolvedDot;
      case 'Rejected':
        return AppTokens.statusRejectedDot;
      default:
        return AppTokens.textSecondary;
    }
  }
}
