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
      title: 'نظام بلاغات المعهد العالي التكنولوجي',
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
      // العربية هي الافتراضي، والاتجاه من اليمين للشمال مفروض على مستوى التطبيق
      // كله عشان أي شاشة ما تفتحش LTR بالغلط.
      builder: (context, child) {
        final arabic = localeProvider.isArabic;
        return Directionality(
          textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const _AuthRouter(),
    );
  }
}

/// يوجّه المستخدم حسب دوره بعد تسجيل الدخول:
/// student → MainNavigationScreen، security/admin → OfficerDashboardScreen
/// (شاشة الأمن داخل ملف security_console_screen.dart)، وأي حالة أخرى → LoginScreen.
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