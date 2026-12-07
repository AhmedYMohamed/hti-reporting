import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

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
                  color: isRejected ? AppTokens.statusRejected : AppTokens.blue,
                ),
                const SizedBox(height: AppTokens.s24),
                Text(
                  isRejected ? 'تم رفض طلب الحساب' : 'حسابك في انتظار موافقة إدارة المعهد',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTokens.s12),
                Text(
                  'الرقم الجامعي: $universityId',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (isRejected && rejectionReason != null) ...[
                  const SizedBox(height: AppTokens.s12),
                  Text(
                    'السبب: $rejectionReason',
                    style: const TextStyle(color: AppTokens.statusRejected),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppTokens.s32),
                ElevatedButton(
                  onPressed: onRefresh,
                  child: const Text('تحديث الحالة'),
                ),
                const SizedBox(height: AppTokens.s12),
                TextButton(
                  onPressed: onLogout,
                  child: const Text('تسجيل خروج'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
