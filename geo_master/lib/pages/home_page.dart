import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/pages/capitals_quiz_page.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/pages/leaderboard_page.dart';
import 'package:geo_master/pages/neighbours_quiz_page.dart';
import 'package:geo_master/pages/phone_codes_quiz_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/pages/us_capitals_quiz_page.dart';
import 'package:geo_master/pages/us_states_quiz_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/us_states_service.dart';
import 'package:geo_master/widgets/game_icon.dart';
import 'package:geo_master/widgets/language_picker.dart';
import 'package:geo_master/widgets/load_error.dart';
import 'package:geo_master/widgets/quiz_setup_sheet.dart';
import 'package:geo_master/widgets/topic_card.dart';
import '../enums/app_language.dart';

class HomePage extends StatefulWidget {
  final AppLanguage currentLanguage;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final bool currentTheme;
  final ValueChanged<bool> onThemeChanged;
  final AppStrings l10n;

  const HomePage({
    super.key,
    required this.currentLanguage,
    required this.onLanguageChanged,
    required this.currentTheme,
    required this.onThemeChanged,
    required this.l10n,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<void> _future = _load();

  Future<void> _load() =>
      Future.wait([CountryService.fetchAll(), USStatesService.fetchAll()]);

  String _optionsLabel(String title) => '$title: ${widget.l10n.gameOptions}';

  Future<void> _chooseGame(
    String title,
    Widget Function(QuizSetup) quiz, {
    bool asksCount = true,
  }) async {
    final setup = await showModalBottomSheet<QuizSetup>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          QuizSetupSheet(title: title, asksCount: asksCount, l10n: widget.l10n),
    );
    if (setup == null || !mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => quiz(setup)));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: SafeArea(
              child: LoadError(
                l10n: widget.l10n,
                onRetry: () => setState(() {
                  _future = _load();
                }),
              ),
            ),
          );
        }

        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          backgroundColor: colorScheme.surface,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'GeoMaster',
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              color: colorScheme.primary,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            MergeSemantics(
                              child: Semantics(
                                label: widget.l10n.lightTheme,
                                child: Switch(
                                  value: widget.currentTheme,
                                  onChanged: widget.onThemeChanged,
                                  thumbIcon: WidgetStateProperty.resolveWith((
                                    states,
                                  ) {
                                    if (states.contains(WidgetState.selected)) {
                                      return const Icon(
                                        Icons.light_mode,
                                        size: 16,
                                        color: Colors.orange,
                                      );
                                    }
                                    return const Icon(
                                      Icons.dark_mode,
                                      size: 16,
                                      color: Colors.indigo,
                                    );
                                  }),
                                ),
                              ),
                            ),
                            LanguagePicker(
                              current: widget.currentLanguage,
                              onChanged: widget.onLanguageChanged,
                            ),
                            IconButton(
                              tooltip: widget.l10n.profile,
                              icon: Icon(
                                AuthService.isLoggedIn
                                    ? Icons.person
                                    : Icons.person_outline,
                                color: colorScheme.primary,
                              ),
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AuthService.isLoggedIn
                                        ? const ProfilePage()
                                        : const AuthPage(),
                                  ),
                                );
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Text(
                    widget.l10n.tagline,
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 28),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const GameIcon('logo', height: 48),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.l10n.welcomeTitle,
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.l10n.welcomeSubtitle,
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LeaderboardPage(),
                        ),
                      );
                      // The player may have signed in there.
                      if (mounted) setState(() {});
                    },
                    icon: const Icon(Icons.leaderboard),
                    label: Text(widget.l10n.leaderboard),
                  ),
                  const SizedBox(height: 28),

                  Semantics(
                    header: true,
                    child: Text(
                      widget.l10n.topicsHeader,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TopicCard(
                    icon: 'flags',
                    label: widget.l10n.flagsTitle,
                    description: widget.l10n.flagsDesc,
                    accentColor: const Color(0xFF1A5FD0),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            FlagsQuizPage(language: widget.currentLanguage),
                      ),
                    ),
                    optionsLabel: _optionsLabel(widget.l10n.flagsTitle),
                    onOptions: () => _chooseGame(
                      widget.l10n.flagsTitle,
                      (setup) => FlagsQuizPage(
                        language: widget.currentLanguage,
                        setup: setup,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  TopicCard(
                    icon: 'capitals',
                    label: widget.l10n.capitalsTitle,
                    description: widget.l10n.capitalsDesc,
                    accentColor: const Color.fromRGBO(46, 125, 50, 1),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CapitalsQuizPage(language: widget.currentLanguage),
                      ),
                    ),
                    optionsLabel: _optionsLabel(widget.l10n.capitalsTitle),
                    onOptions: () => _chooseGame(
                      widget.l10n.capitalsTitle,
                      (setup) => CapitalsQuizPage(
                        language: widget.currentLanguage,
                        setup: setup,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  TopicCard(
                    icon: 'neighbours',
                    label: widget.l10n.neighboursTitle,
                    description: widget.l10n.neighboursDesc,
                    accentColor: const Color(0xFF6A3FB5),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NeighboursQuizPage(
                          language: widget.currentLanguage,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  TopicCard(
                    icon: 'states',
                    label: widget.l10n.usTitle,
                    description: widget.l10n.usDescription,
                    accentColor: const Color.fromARGB(255, 165, 6, 32),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            USStatesQuizPage(language: widget.currentLanguage),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  TopicCard(
                    icon: 'us_capitals',
                    label: widget.l10n.usCapitalsTitle,
                    description: widget.l10n.usCapitalsDesc,
                    accentColor: const Color(0xFF0B2A5B),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => USCapitalsQuizPage(
                          language: widget.currentLanguage,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  TopicCard(
                    icon: 'countries',
                    label: widget.l10n.mapGuessTitle,
                    description: widget.l10n.mapGuessDescription,
                    accentColor: const Color(0xFF0B7A75),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CountriesMapPage(language: widget.currentLanguage),
                      ),
                    ),
                    optionsLabel: _optionsLabel(widget.l10n.mapGuessTitle),
                    onOptions: () => _chooseGame(
                      widget.l10n.mapGuessTitle,
                      (setup) => CountriesMapPage(
                        language: widget.currentLanguage,
                        setup: setup,
                      ),
                      asksCount: false,
                    ),
                  ),

                  const SizedBox(height: 14),
                  TopicCard(
                    icon: 'phone_codes',
                    label: widget.l10n.phoneCodesTitle,
                    description: widget.l10n.phoneCodesDesc,
                    accentColor: const Color(0xFF9A3412),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PhoneCodesQuizPage(
                          language: widget.currentLanguage,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  TopicCard(
                    icon: 'soon',
                    label: widget.l10n.soon,
                    description: widget.l10n.soon,
                    accentColor: const Color(0xFF44546E),
                    comingSoon: true,
                    comingSoonLabel: widget.l10n.soon,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
