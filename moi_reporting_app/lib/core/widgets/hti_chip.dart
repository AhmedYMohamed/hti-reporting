import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

class HtiChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? icon;

  const HtiChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.d(context, AppMotion.fast),
        height: AppTokens.chipHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s12),
        decoration: BoxDecoration(
          color: selected ? AppTokens.navy900 : AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusChip),
          border: Border.all(color: selected ? AppTokens.navy900 : AppTokens.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: AppTokens.s4),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? Colors.white : AppTokens.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
