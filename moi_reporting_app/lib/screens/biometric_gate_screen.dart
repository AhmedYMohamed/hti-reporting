import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_tokens.dart';
import '../core/widgets/orbit_hero.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';

class BiometricGateScreen extends StatefulWidget {
  const BiometricGateScreen({super.key});

  @override
  State<BiometricGateScreen> createState() => _BiometricGateScreenState();
}

class _BiometricGateScreenState extends State<BiometricGateScreen> {
  @override
  void initState() {
    super.initState();
    // محاولة فتح تلقائية أول ما الشاشة تفتح
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authenticate();
    });
  }

  Future<void> _authenticate() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.verifyBiometric();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: Stack(
        children: [
          Column(
            children: [
              OrbitHero(
                height: 320,
                moonAngle: 0.95,
                child: _buildHero(loc),
              ),
              Expanded(child: ColoredBox(color: AppTokens.bg)),
            ],
          ),
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 236, bottom: AppTokens.s24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s20),
                child: _buildCard(auth, loc),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(AppLocalizations? loc) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s20,
        AppTokens.s20,
        0,
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(color: AppTokens.turquoise500, width: 2.5),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.fingerprint,
                size: 34, color: Colors.white),
          ),
          const SizedBox(height: AppTokens.s16),
          Text(
            loc?.translate('appLockedTitle') ?? 'التطبيق مقفول',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTokens.s4),
          Text(
            loc?.translate('appLockedSubtitle') ??
                'افتح بالبصمة أو بكلمة السر',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(AuthProvider auth, AppLocalizations? loc) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.s20),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
        boxShadow: AppTokens.loginShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppTokens.iconBox,
                height: AppTokens.iconBox,
                decoration: BoxDecoration(
                  color: AppTokens.iconBoxBg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.lock_outline_rounded,
                    size: 20, color: AppTokens.blue600),
              ),
              const SizedBox(width: AppTokens.s12),
              Expanded(
                child: Text(
                  'جلسة مقفولة لحماية بياناتك',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.text,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s20),
          if (auth.isAuthenticating)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppTokens.s12),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppTokens.blue600,
                  ),
                ),
              ),
            )
          else ...[
            Pressable(
              onTap: _authenticate,
              haptic: true,
              child: Container(
                height: AppTokens.buttonHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppTokens.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  boxShadow: AppTokens.primaryBtnShadow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.fingerprint,
                        size: 20, color: Colors.white),
                    const SizedBox(width: AppTokens.s8),
                    Text(
                      loc?.translate('verifyIdentity') ?? 'تأكيد الهوية',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.s8),
            Pressable(
              onTap: () => auth.logout(),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTokens.s12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout_rounded,
                        size: 16, color: AppTokens.textSecondary),
                    const SizedBox(width: AppTokens.s8),
                    Text(
                      loc?.translate('useDifferentAccount') ??
                          'استخدم حساب تاني',
                      style: const TextStyle(
                        color: AppTokens.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}