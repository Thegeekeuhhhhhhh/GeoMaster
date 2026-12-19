import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/home_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/pages/reset_password_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/settings_service.dart';
import 'package:geo_master/widgets/auth_gate.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Flutter web hides the app from screen readers until this is on.
  if (kIsWeb) binding.ensureSemantics();

  await Future.wait([AuthService.initialize(), SettingsService.initialize()]);

  runApp(const GeoMasterApp());
}

class GeoMasterApp extends StatefulWidget {
  const GeoMasterApp({super.key});

  @override
  State<GeoMasterApp> createState() => _GeoMasterAppState();
}

class _GeoMasterAppState extends State<GeoMasterApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late final StreamSubscription<AuthUser?> _authSubscription;
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _authSubscription = AuthService.authStateStream.listen((user) {
      setState(() {});
      if (user != null) _savePendingScores();
    });
    final token = AuthService.resetToken;
    if (token != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigator.currentState?.push(
          MaterialPageRoute(builder: (_) => ResetPasswordPage(token: token)),
        );
      });
    }
    final linkMessage = AuthService.linkMessage;
    if (linkMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Back to where the player left the app.
        if (AuthService.isLoggedIn) {
          _navigator.currentState?.push(
            MaterialPageRoute(builder: (_) => const ProfilePage()),
          );
        }
        _messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(linkMessage)),
        );
      });
    }
    // The session may just have been opened by Google, GitHub or Discord.
    WidgetsBinding.instance.addPostFrameCallback((_) => _savePendingScores());
  }

  void _savePendingScores() {
    final messenger = _messengerKey.currentState;
    if (messenger != null) savePendingScores(messenger);
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  void _setLanguage(AppLanguage lang) => setState(() {
    SettingsService.setLanguage(lang);
  });

  void _setTheme(bool light) => setState(() {
    SettingsService.setTheme(light ? ThemeMode.light : ThemeMode.dark);
  });

  @override
  Widget build(BuildContext context) {
    final language = SettingsService.language;
    final light = switch (SettingsService.theme) {
      ThemeMode.light => true,
      ThemeMode.dark => false,
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.light,
    };

    return MaterialApp(
      title: 'GeoMaster',
      navigatorKey: _navigator,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      locale: Locale(language.localeCode),
      supportedLocales: [
        for (final lang in AppLanguage.values) Locale(lang.localeCode),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A73E8),
          brightness: Brightness.light,
        ),
        fontFamily: 'Georgia',
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A73E8),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Georgia',
        useMaterial3: true,
      ),
      themeMode: light ? ThemeMode.light : ThemeMode.dark,
      home: HomePage(
        currentLanguage: language,
        onLanguageChanged: _setLanguage,
        currentTheme: light,
        onThemeChanged: _setTheme,
        l10n: AppStrings.of(language),
      ),
    );
  }
}
