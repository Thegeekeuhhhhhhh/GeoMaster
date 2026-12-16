import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/home_page.dart';
import 'package:geo_master/services/auth_service.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Flutter web hides the app from screen readers until this is on.
  if (kIsWeb) binding.ensureSemantics();

  await AuthService.initialize();

  runApp(const GeoMasterApp());
}

class GeoMasterApp extends StatefulWidget {
  const GeoMasterApp({super.key});

  @override
  State<GeoMasterApp> createState() => _GeoMasterAppState();
}

class _GeoMasterAppState extends State<GeoMasterApp> {
  AppLanguage _language = AppLanguage.english;
  bool _theme = true;
  late final StreamSubscription<AuthUser?> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = AuthService.authStateStream.listen((_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  void _setLanguage(AppLanguage lang) => setState(() => _language = lang);
  void _setTheme(bool theme) => setState(() => _theme = theme);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeoMaster',
      debugShowCheckedModeBanner: false,
      locale: Locale(_language.localeCode),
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
      themeMode: _theme ? ThemeMode.light : ThemeMode.dark,
      home: HomePage(
        currentLanguage: _language,
        onLanguageChanged: _setLanguage,
        currentTheme: _theme,
        onThemeChanged: _setTheme,
        l10n: AppStrings.of(_language),
      ),
    );
  }
}
