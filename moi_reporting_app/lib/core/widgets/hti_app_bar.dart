import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

class HtiAppBar extends StatelessWidget {
  final String title;
  final Widget? backIcon;
  final VoidCallback? onBack;

  const HtiAppBar({
    super.key,
    required this.title,
    this.backIcon,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppTokens.appBar,
      padding: const EdgeInsets.only(
        top: AppTokens.s32 + AppTokens.s12,
        left: AppTokens.s20,
        right: AppTokens.s20,
      ),
      alignment: Alignment.centerRight,
      child: Row(
        children: [
          if (onBack != null && backIcon != null) ...[
            Pressable(
              onTap: onBack,
              child: Container(
                width: AppTokens.iconBox,
                height: AppTokens.iconBox,
                decoration: BoxDecoration(
                  color: AppTokens.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                  border: Border.all(color: AppTokens.line),
                ),
                alignment: Alignment.center,
                child: backIcon,
              ),
            ),
            const SizedBox(width: AppTokens.s12),
          ],
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
