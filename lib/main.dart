import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:freshapp/features/initial_screens/splash_screen.dart';
import 'core/localization/translation_service.dart';
import 'core/session/session.dart';
import 'core/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TranslationService.init();
  await Firebase.initializeApp();

  // 🔥 Restore saved session
  await userSession.loadUser();

  // 🔥 Restore saved language
  final prefs = await SharedPreferences.getInstance();
  final savedLang = prefs.getString("app_language") ?? "en";

  // 🔥 1️⃣ Load cached translations first (fast startup)
  await TranslationService.loadFromCache(savedLang);

  // 🔥 2️⃣ Then refresh from API (latest text)
  await TranslationService.loadFromApi(savedLang);

  FlutterError.onError = (FlutterErrorDetails details) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      fatal: true,
    );
    return true;
  };

  runApp(MyApp(languageCode: savedLang));
}

class MyApp extends StatefulWidget {
  final String languageCode;

  const MyApp({
    super.key,
    this.languageCode = "en",
  });

  // 🔥 This allows changing language from anywhere
  static void setLocale(BuildContext context, Locale newLocale) {
    final state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = Locale(widget.languageCode);
  }

  void changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: userSession.isLoggedIn,
      builder: (context, isLoggedIn, child) {
        return MaterialApp(
          title: 'Fresh App',
          theme: AppTheme.lightTheme,
          debugShowCheckedModeBanner: false,

          locale: _locale,

          supportedLocales: const [
            Locale('en'),
            Locale('fr'),
            Locale('es'),
            Locale('de'),
            Locale('ar'),
          ],

          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          // 🔥 RTL support for Arabic
          // builder: (context, child) {
          //   final locale = Localizations.localeOf(context);
          //   return Directionality(
          //     textDirection: locale.languageCode == 'ar'
          //         ? TextDirection.rtl
          //         : TextDirection.ltr,
          //     child: child!,
          //   );
          // },

          home: const SplashScreen(),
        );
      },
    );
  }
}
