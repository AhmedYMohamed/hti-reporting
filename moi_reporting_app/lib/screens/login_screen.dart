import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_tokens.dart';
import '../core/widgets/orbit_hero.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import 'pending_activation_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _universityIdController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hasBiometrics = false;
  bool _obscure = true;
  int _roleTab = 0;
  bool _isArabic = true;

  String _t(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isArabic = Localizations.localeOf(context).languageCode == 'ar';
  }

  @override
  void dispose() {
    _universityIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometrics() async {
    final auth = context.read<AuthProvider>();
    final hasCreds = await auth.hasBiometricCredentials();
    if (mounted) setState(() => _hasBiometrics = hasCreds);
    if (hasCreds) _triggerBiometricLogin();
  }

  Future<void> _triggerBiometricLogin() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    await auth.loginWithBiometrics();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppTokens.danger : AppTokens.success,
      ),
    );
  }

  Future<void> _login() async {
    final loc = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    try {
      await auth.login(
        _universityIdController.text.trim(),
        _passwordController.text,
      );
      // التوجيه بيحصل تلقائياً من _AuthRouter في main.dart.
    } on AccountPendingException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.message.isEmpty
            ? _t('حسابك في انتظار موافقة الإدارة', 'Your account is awaiting approval')
            : e.message,
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PendingActivationScreen(
            universityId: _universityIdController.text.trim(),
            status: 'pending',
            onRefresh: () => Navigator.of(context).pop(),
            onLogout: () => Navigator.of(context).pop(),
          ),
        ),
      );
    } on AccountRejectedException catch (e) {
      _showMessage(
        e.message.isEmpty
            ? (loc?.translate('accountRejected') ??
                _t('تم رفض حسابك، تواصل مع شؤون الطلاب',
                    'Your account was rejected. Contact student affairs.'))
            : e.message,
        error: true,
      );
    } catch (e) {
      final errStr = e.toString();
      final isBadCredentials = errStr.contains('401') ||
          errStr.contains('بيانات الدخول') ||
          errStr.contains('Invalid') ||
          errStr.contains('incorrect');
      _showMessage(
        isBadCredentials
            ? (loc?.translate('incorrectPassword') ??
                _t('الرقم الجامعي أو كلمة السر غير صحيحة',
                    'Wrong university ID or password'))
            : (loc?.translate('loginFailed', params: {'error': errStr}) ??
                _t('تعذر تسجيل الدخول: $errStr', 'Sign-in failed: $errStr')),
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: Stack(
        children: [
          Column(
            children: [
              OrbitHero(
                height: 330,
                moonAngle: 1.05,
                child: _buildHeroHeader(),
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
                child: Column(
                  children: [
                    _buildCard(isLoading),
                    const SizedBox(height: AppTokens.s20),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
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
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTokens.surface,
              border: Border.all(color: AppTokens.turquoise500, width: 3),
              boxShadow: AppTokens.floatingShadow,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.account_balance_rounded,
              color: AppTokens.navy900,
              size: 30,
            ),
          ),
          const SizedBox(height: AppTokens.s16),
          Text(
            _t('بلاغات المعهد', 'Institute Reports'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTokens.s4),
          Text(
            _t('المعهد العالي التكنولوجي · العاشر من رمضان',
                'Higher Technological Institute · 10th of Ramadan'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.s20),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
        boxShadow: AppTokens.loginShadow,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildRoleTabs(),
            const SizedBox(height: AppTokens.s20),
            TextFormField(
              controller: _universityIdController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: _fieldDecoration(
                hint: _roleTab == 0
                    ? _t('الرقم الجامعي', 'University ID')
                    : _t('رقم الموظف', 'Staff ID'),
                icon: Icons.badge_outlined,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? _t('ادخل الرقم الجامعي', 'Enter your university ID')
                  : null,
            ),
            const SizedBox(height: AppTokens.s12),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscure,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: _fieldDecoration(
                hint: _t('كلمة المرور', 'Password'),
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppTokens.textSecondary,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (value) => value == null || value.isEmpty
                  ? _t('ادخل كلمة المرور', 'Enter your password')
                  : null,
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => _showMessage(
                  _t('تواصل مع شؤون الطلاب لإعادة تعيين كلمة السر',
                      'Contact student affairs to reset your password'),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppTokens.s4),
                  minimumSize: const Size(0, AppTokens.touchMin - 20),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  _t('نسيت كلمة المرور؟', 'Forgot password?'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.blue600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.s8),
            Pressable(
              onTap: isLoading ? null : _login,
              haptic: true,
              child: Container(
                height: AppTokens.buttonHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppTokens.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  boxShadow: AppTokens.primaryBtnShadow,
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _t('تسجيل الدخول', 'Sign in'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppTokens.s12),
            Pressable(
              onTap: _onBiometricTap,
              child: Container(
                height: AppTokens.buttonHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTokens.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  border: Border.all(color: AppTokens.turquoise500, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.fingerprint,
                      size: 20,
                      color: AppTokens.turquoise500,
                    ),
                    const SizedBox(width: AppTokens.s8),
                    Text(
                      _t('الدخول بالبصمة', 'Sign in with fingerprint'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.turquoise500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onBiometricTap() async {
    if (!_hasBiometrics) {
      _showMessage(
        _t('سجّل دخول لأول مرة الأول، وبعدها البصمة هتشتغل',
            'Sign in once with your password first, then fingerprint works'),
      );
      return;
    }
    await _triggerBiometricLogin();
  }

  Widget _buildRoleTabs() {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(
        color: AppTokens.bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusField),
      ),
      child: Row(
        children: [
          _buildRoleTab(0, _t('طالب', 'Student')),
          _buildRoleTab(1, _t('أمن الجامعة', 'Security')),
        ],
      ),
    );
  }

  Widget _buildRoleTab(int index, String label) {
    final selected = _roleTab == index;
    return Expanded(
      child: Pressable(
        onTap: () {
          setState(() => _roleTab = index);
          context.read<AuthProvider>().setSelectedRole(
                index == 0 ? 'student' : 'security',
              );
        },
        child: AnimatedContainer(
          duration: AppMotion.d(context, AppMotion.fast),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppTokens.navy900 : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppTokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    final radius = BorderRadius.circular(AppTokens.radiusField);
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppTokens.textSecondary,
      ),
      filled: true,
      fillColor: AppTokens.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppTokens.s16,
        vertical: AppTokens.s16,
      ),
      prefixIcon: Icon(icon, size: 20, color: AppTokens.textSecondary),
      suffixIcon: suffix,
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.line, width: 1.2),
      ),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.line, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.blue600, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.danger, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.danger, width: 1.8),
      ),
      errorStyle: const TextStyle(fontSize: 11, color: AppTokens.danger),
    );
  }

  Widget _buildFooter() {
    return Pressable(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.s12),
        child: Text(
          _t('لسه مفيش حساب؟ سجّل بالرقم الجامعي',
              "Don't have an account? Register with your university ID"),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppTokens.blue600,
          ),
        ),
      ),
    );
  }
}