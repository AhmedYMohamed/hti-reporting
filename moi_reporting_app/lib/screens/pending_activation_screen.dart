import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';
import '../core/widgets/pressable.dart';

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
    final accent = isRejected ? AppTokens.danger : AppTokens.blue600;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppTokens.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTokens.s20),
            child: Column(
              children: [
                const SizedBox(height: AppTokens.s32),
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.1),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isRejected
                        ? Icons.cancel_outlined
                        : Icons.hourglass_top_rounded,
                    size: 38,
                    color: accent,
                  ),
                ),
                const SizedBox(height: AppTokens.s20),
                Text(
                  isRejected
                      ? 'تم رفض طلب الحساب'
                      : 'حسابك في انتظار موافقة إدارة المعهد',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppTokens.s8),
                Text(
                  isRejected
                      ? 'لو في حاجة مش واضحة، كلّم شؤون الطلاب وقولهم رقمك الجامعي.'
                      : 'المراجعة بتاخد وقت قصير. اضغط تحديث الحالة بعد شوية.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTokens.textSecondary,
                    height: 1.8,
                  ),
                ),
                const SizedBox(height: AppTokens.s20),
                Container(
                  padding: const EdgeInsets.all(AppTokens.s16),
                  decoration: BoxDecoration(
                    color: AppTokens.surface,
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    border: Border.all(color: AppTokens.line),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: AppTokens.iconBox,
                            height: AppTokens.iconBox,
                            decoration: BoxDecoration(
                              color: AppTokens.iconBoxBg,
                              borderRadius:
                                  BorderRadius.circular(AppTokens.radiusIcon),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(Icons.badge_outlined,
                                size: 20, color: AppTokens.blue600),
                          ),
                          const SizedBox(width: AppTokens.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'الرقم الجامعي',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppTokens.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  universityId,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTokens.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (isRejected && rejectionReason != null) ...[
                        const SizedBox(height: AppTokens.s12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppTokens.s12),
                          decoration: BoxDecoration(
                            color: AppTokens.danger.withValues(alpha: 0.08),
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusField),
                            border: Border.all(
                              color: AppTokens.danger.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'سبب الرفض',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.danger,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                rejectionReason!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTokens.text,
                                  height: 1.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.s24),
                Pressable(
                  onTap: onRefresh,
                  haptic: true,
                  child: Container(
                    height: AppTokens.buttonHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppTokens.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                      boxShadow: AppTokens.primaryBtnShadow,
                    ),
                    child: const Text(
                      'تحديث الحالة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s12),
                Pressable(
                  onTap: onLogout,
                  child: Container(
                    height: AppTokens.buttonHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppTokens.surface,
                      borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                      border: Border.all(color: AppTokens.line),
                    ),
                    child: const Text(
                      'تسجيل خروج',
                      style: TextStyle(
                        color: AppTokens.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}