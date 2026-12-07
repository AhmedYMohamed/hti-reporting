import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_tokens.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../widgets/language_switcher_button.dart';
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

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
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
      // Ø§Ù„ØªÙˆØ¬ÙŠÙ‡ Ø¨ÙŠØ­ØµÙ„ ØªÙ„Ù‚Ø§Ø¦ÙŠØ§Ù‹ Ù…Ù† _AuthRouter ÙÙŠ main.dart.
    } on AccountPendingException catch (e) {
      if (!mounted) return;
      _showMessage(e.message.isEmpty ? 'Ø­Ø³Ø§Ø¨Ùƒ ÙÙŠ Ø§Ù†ØªØ¸Ø§Ø± Ù…ÙˆØ§ÙÙ‚Ø© Ø§Ù„Ø¥Ø¯Ø§Ø±Ø©' : e.message);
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
            ? (loc?.translate('accountRejected') ?? 'ØªÙ… Ø±ÙØ¶ Ø­Ø³Ø§Ø¨ÙƒØŒ ØªÙˆØ§ØµÙ„ Ù…Ø¹ Ø´Ø¤ÙˆÙ† Ø§Ù„Ø·Ù„Ø§Ø¨')
            : e.message,
        error: true,
      );
    } catch (e) {
      final errStr = e.toString();
      String errorMsg;
      if (errStr.contains('401') || errStr.contains('Ø¨ÙŠØ§Ù†Ø§Øª Ø§Ù„Ø¯Ø®ÙˆÙ„')) {
        errorMsg = loc?.translate('incorrectPassword') ??
            'Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ Ø£Ùˆ ÙƒÙ„Ù…Ø© Ø§Ù„Ø³Ø± ØºÙŠØ± ØµØ­ÙŠØ­Ø©';
      } else {
        errorMsg =
            loc?.translate('loginFailed', params: {'error': errStr}) ??
                'ØªØ¹Ø°Ø± ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„: $errStr';
      }
      _showMessage(errorMsg, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: LanguageSwitcherButton(),
              ),
              const SizedBox(height: AppTokens.s24),
              Container(
                padding: const EdgeInsets.all(AppTokens.s24),
                decoration: BoxDecoration(
                  gradient: AppTokens.heroGradient,
                  borderRadius: BorderRadius.circular(AppTokens.radiusHero),
                  boxShadow: AppTokens.loginShadow,
                ),
                child: Column(
                  children: [
                    Container(
                      width: AppTokens.iconBox + 18,
                      height: AppTokens.iconBox + 18,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                      ),
                      child: const Icon(Icons.school_rounded,
                          color: AppTokens.turquoise500, size: 34),
                    ),
                    const SizedBox(height: AppTokens.s16),
                    Text(
                      loc?.translate('appTitle') ??
                          'Ø§Ù„Ù…Ø¹Ù‡Ø¯ Ø§Ù„Ø¹Ø§Ù„ÙŠ Ø§Ù„ØªÙƒÙ†ÙˆÙ„ÙˆØ¬ÙŠ Ø¨Ø§Ù„Ø¹Ø§Ø´Ø± Ù…Ù† Ø±Ù…Ø¶Ø§Ù†',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppTokens.s4),
                    Text(
                      loc?.translate('signInSub') ?? 'Ø³Ø¬Ù‘Ù„ Ø¯Ø®ÙˆÙ„Ùƒ Ø¨Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.s32),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _universityIdController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText:
                            loc?.translate('universityId') ?? 'Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? (loc?.translate('pleaseEnterUniversityId') ??
                                  'Ø§Ø¯Ø®Ù„ Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ')
                              : null,
                    ),
                    const SizedBox(height: AppTokens.s16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: loc?.translate('password') ?? 'ÙƒÙ„Ù…Ø© Ø§Ù„Ø³Ø±',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? (loc?.translate('pleaseEnterPassword') ??
                                  'Ø§Ø¯Ø®Ù„ ÙƒÙ„Ù…Ø© Ø§Ù„Ø³Ø±')
                              : null,
                    ),
                    const SizedBox(height: AppTokens.s24),
                    SizedBox(
                      height: AppTokens.buttonHeight,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _login,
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
                                loc?.translate('login') ?? 'Ø¯Ø®ÙˆÙ„',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                      ),
                    ),
                    if (_hasBiometrics) ...[
                      const SizedBox(height: AppTokens.s12),
                      SizedBox(
                        height: AppTokens.buttonHeight,
                        child: OutlinedButton.icon(
                          onPressed: _triggerBiometricLogin,
                          icon: const Icon(Icons.fingerprint),
                          label: const Text('Ø¯Ø®ÙˆÙ„ Ø¨Ø§Ù„Ø¨ØµÙ…Ø©'),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppTokens.s16),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegisterScreen()),
                      ),
                      child: Text(
                        loc?.translate('noAccountRegister') ??
                            'Ù…Ø¹Ù†Ø¯ÙƒØ´ Ø­Ø³Ø§Ø¨ØŸ Ø³Ø¬Ù‘Ù„ Ù…Ù† Ù‡Ù†Ø§',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.s24),
              if (kIsWeb)
                Text(
                  'ØªØ·Ø¨ÙŠÙ‚ Ø§Ù„Ù…ÙˆØ¨Ø§ÙŠÙ„ Ù‡Ùˆ Ø§Ù„Ù…Ø³Ø§Ø± Ø§Ù„Ø±Ø³Ù…ÙŠ Ù„ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¨Ù„Ø§ØºØ§Øª',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTokens.textSecondary, fontSize: 12),
                ),
            ],
          ),
        ),
      ),
    );
  }
}