import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/security_console_screen.dart';
import 'services/permission_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Permissions only exist on mobile. On web and desktop the plugin throws,
  // and an exception here leaves the app with a blank screen.
  if (!kIsWeb) {
    try {
      await PermissionService.requestAllPermissionsIfFirstLaunch();
    } catch (_) {
      // ignore: permissions are optional for the app to start
    }
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: const HtiReportingApp(),
    ),
  );
}

class HtiReportingApp extends StatelessWidget {
  const HtiReportingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'Ù†Ø¸Ø§Ù… Ø¨Ù„Ø§ØºØ§Øª Ø§Ù„Ù…Ø¹Ù‡Ø¯ Ø§Ù„Ø¹Ø§Ù„ÙŠ Ø§Ù„ØªÙƒÙ†ÙˆÙ„ÙˆØ¬ÙŠ',
      debugShowCheckedModeBanner: false,
      locale: localeProvider.locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      home: const _AuthRouter(),
    );
  }
}

/// ÙŠÙˆØ¬Ù‘Ù‡ Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ø­Ø³Ø¨ Ø¯ÙˆØ±Ù‡ Ø¨Ø¹Ø¯ ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„:
/// student â†’ MainNavigationScreenØŒ security/admin â†’ OfficerDashboardScreen
/// (Ø´Ø§Ø´Ø© Ø§Ù„Ø£Ù…Ù† Ø¯Ø§Ø®Ù„ Ù…Ù„Ù security_console_screen.dart)ØŒ ÙˆØ£ÙŠ Ø­Ø§Ù„Ø© Ø£Ø®Ø±Ù‰ â†’ LoginScreen.
class _AuthRouter extends StatelessWidget {
  const _AuthRouter();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    if (auth.role == 'security' || auth.role == 'admin') {
      return const OfficerDashboardScreen();
    }
    return const MainNavigationScreen();
  }
}