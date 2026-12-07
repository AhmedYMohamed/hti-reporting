import 'package:flutter/material.dart';
import '../core/theme/app_tokens.dart';

class PendingActivationScreen extends StatelessWidget {
  final String universityId;
  final String status;
  final String? rejectionReason;
  final VoidCallback onRefresh;
  final VoidCallback onLogout;

  const PendingActivationScreen({
    super.key,
    required this.universityId,
    this.status = 'pending',
    this.rejectionReason,
    required this.onRefresh,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isRejected = status == 'rejected';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppTokens.beige,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.s24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isRejected ? Icons.cancel_outlined : Icons.hourglass_top_rounded,
                  size: 64,
                  color: isRejected ? AppTokens.statusRejectedFg : AppTokens.blue600,
                ),
                const SizedBox(height: AppTokens.s24),
                Text(
                  isRejected ? 'ØªÙ… Ø±ÙØ¶ Ø·Ù„Ø¨ Ø§Ù„Ø­Ø³Ø§Ø¨' : 'Ø­Ø³Ø§Ø¨Ùƒ ÙÙŠ Ø§Ù†ØªØ¸Ø§Ø± Ù…ÙˆØ§ÙÙ‚Ø© Ø¥Ø¯Ø§Ø±Ø© Ø§Ù„Ù…Ø¹Ù‡Ø¯',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTokens.s12),
                Text(
                  'Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ: $universityId',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (isRejected && rejectionReason != null) ...[
                  const SizedBox(height: AppTokens.s12),
                  Text(
                    'Ø§Ù„Ø³Ø¨Ø¨: $rejectionReason',
                    style: const TextStyle(color: AppTokens.statusRejectedFg),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppTokens.s32),
                ElevatedButton(
                  onPressed: onRefresh,
                  child: const Text('ØªØ­Ø¯ÙŠØ« Ø§Ù„Ø­Ø§Ù„Ø©'),
                ),
                const SizedBox(height: AppTokens.s12),
                TextButton(
                  onPressed: onLogout,
                  child: const Text('ØªØ³Ø¬ÙŠÙ„ Ø®Ø±ÙˆØ¬'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}