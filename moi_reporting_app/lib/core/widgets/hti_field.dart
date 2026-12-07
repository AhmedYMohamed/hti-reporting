import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

class HtiField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final String? errorText;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool enabled;

  const HtiField({
    super.key,
    this.controller,
    required this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: maxLines == 1 ? AppTokens.fieldHeight : null,
          decoration: BoxDecoration(
            color: enabled ? AppTokens.surface : AppTokens.bg,
            borderRadius: BorderRadius.circular(AppTokens.radiusField),
            border: Border.all(
              color: hasError ? AppTokens.danger : AppTokens.line,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s12),
          child: Row(
            children: [
              if (prefixIcon != null) ...[
                prefixIcon!,
                const SizedBox(width: AppTokens.s8),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscureText,
                  maxLines: maxLines,
                  keyboardType: keyboardType,
                  enabled: enabled,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTokens.textSecondary,
                        ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (suffixIcon != null) suffixIcon!,
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppTokens.s4),
          Text(
            errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTokens.danger),
          ),
        ],
      ],
    );
  }
}
