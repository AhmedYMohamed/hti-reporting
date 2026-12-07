import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Widget? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null && !loading;
    return Pressable(
      onTap: loading ? null : onPressed,
      haptic: true,
      child: Container(
        height: AppTokens.buttonHeight,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: disabled ? null : AppTokens.primaryGradient,
          color: disabled ? AppTokens.line : null,
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          boxShadow: disabled ? null : AppTokens.primaryBtnShadow,
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  icon!,
                  const SizedBox(width: AppTokens.s8),
                ],
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: disabled ? AppTokens.textDisabled : Colors.white,
                      ),
                ),
              ],
            ),
            if (loading) ...[
              const SizedBox(height: AppTokens.s4),
              Container(
                width: AppTokens.s32,
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(AppTokens.pill),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return Pressable(
      onTap: onPressed,
      child: Container(
        height: AppTokens.buttonHeight,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          border: Border.all(
            color: disabled ? AppTokens.line : AppTokens.blue600,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: AppTokens.s8),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: disabled ? AppTokens.textDisabled : AppTokens.blue600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
