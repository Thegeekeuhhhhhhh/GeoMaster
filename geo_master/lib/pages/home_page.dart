import 'package:flutter/material.dart';
import 'package:geo_master/enums/game_mode.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/game.dart';
import 'package:geo_master/models/quiz_setup.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/pages/border_journey_page.dart';
import 'package:geo_master/pages/capitals_quiz_page.dart';
import 'package:geo_master/pages/countries_map_page.dart';
import 'package:geo_master/pages/country_tries_page.dart';
import 'package:geo_master/pages/flashcards_page.dart';
import 'package:geo_master/pages/higher_lower_page.dart';
import 'package:geo_master/pages/mystery_country_page.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/pages/leaderboard_page.dart';
import 'package:geo_master/pages/locate_countries_page.dart';
import 'package:geo_master/pages/locate_states_page.dart';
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

  Future<void> _open(Game game) async {
    final setup = await showModalBottomSheet<QuizSetup>(
      context: context,
      isScrollControlled: true,
      builder: (_) => QuizSetupSheet(game: game, l10n: widget.l10n),
    );
    if (setup == null || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => game.page(setup)),
    );
  }

  /// Only once the data is loaded.
  List<Game> get _games {
    final l10n = widget.l10n;
    final language = widget.currentLanguage;
    int countriesIn(QuizSetup setup) =>
        CountryService.memory!.where(setup.includes).length;
    const chooseOrType = [GameMode.choose, GameMode.type];
    const typeOrClick = [GameMode.type, GameMode.map];
    return [
      Game(
        icon: 'flags',
        title: l10n.flagsTitle,
        description: l10n.flagsDesc,
        color: const Color(0xFF1A5FD0),
        modes: chooseOrType,
        hasContinents: true,
        total: countriesIn,
        page: (setup) => FlagsQuizPage(language: language, setup: setup),
      ),
      Game(
        icon: 'capitals',
        title: l10n.capitalsTitle,
        description: l10n.capitalsDesc,
        color: const Color(0xFF2E7D32),
        modes: chooseOrType,
        hasContinents: true,
        total: countriesIn,
        page: (setup) => CapitalsQuizPage(language: language, setup: setup),
      ),
      Game(
        icon: 'countries',
        title: l10n.mapGuessTitle,
        description: l10n.mapGuessDescription,
        color: const Color(0xFF0B7A75),
        modes: typeOrClick,
        hasContinents: true,
        standardCount: null,
        total: countriesIn,
        page: (setup) => setup.mode == GameMode.map
            ? LocateCountriesPage(language: language, setup: setup)
            : CountriesMapPage(language: language, setup: setup),
      ),
      Game(
        icon: 'neighbours',
        title: l10n.neighboursTitle,
        description: l10n.neighboursDesc,
        color: const Color(0xFF6A3FB5),
        total: (_) => NeighboursQuizPage.askedCountries().length,
        page: (setup) => NeighboursQuizPage(language: language, setup: setup),
      ),
      Game(
        icon: 'states',
        title: l10n.usTitle,
        description: l10n.usDescription,
        color: const Color(0xFFA50620),
        modes: typeOrClick,
        standardCount: null,
        total: (setup) => setup.mode == GameMode.map
            ? LocateStatesPage.askedStates().length
            : USStatesService.memory!.length,
        page: (setup) => setup.mode == GameMode.map
            ? LocateStatesPage(language: language, setup: setup)
            : USStatesQuizPage(language: language, setup: setup),
      ),
      Game(
        icon: 'us_capitals',
        title: l10n.usCapitalsTitle,
        description: l10n.usCapitalsDesc,
        color: const Color(0xFF0B2A5B),
        modes: chooseOrType,
        total: (_) => USCapitalsQuizPage.askedStates().length,
        page: (setup) => USCapitalsQuizPage(language: language, setup: setup),
      ),
      Game(
        icon: 'phone_codes',
        title: l10n.phoneCodesTitle,
        description: l10n.phoneCodesDesc,
        color: const Color(0xFF9A3412),
        total: (_) => PhoneCodesQuizPage.askedCodes().length,
        page: (setup) => PhoneCodesQuizPage(language: language, setup: setup),
      ),
      Game(
        icon: 'tries',
        title: l10n.triesTitle,
        description: l10n.triesDesc,
        color: const Color(0xFF15803D),
        hasContinents: true,
        standardCount: 5,
        counts: const [1, 5, 10],
        total: countriesIn,
        page: (setup) => CountryTriesPage(language: language, setup: setup),
      ),
      Game(
        icon: 'mystery',
        title: l10n.mysteryTitle,
        description: l10n.mysteryDesc,
        color: const Color(0xFF4C1D95),
        modes: const [GameMode.random, GameMode.daily],
        hasContinents: true,
        standardCount: 5,
        counts: const [1, 5, 10],
        total: countriesIn,
        page: (setup) => MysteryCountryPage(language: language, setup: setup),
      ),
      Game(
        icon: 'journey',
        title: l10n.journeyTitle,
        description: l10n.journeyDesc,
        color: const Color(0xFFB45309),
        standardCount: 5,
        counts: const [1, 5, 10],
        total: countriesIn,
        page: (setup) => BorderJourneyPage(language: language, setup: setup),
      ),
      Game(
        icon: 'higher_lower',
        title: l10n.higherTitle,
        description: l10n.higherDesc,
        color: const Color(0xFFBE185D),
        hasContinents: true,
        standardCount: 50,
        counts: const [10, 20, 50],
        total: countriesIn,
        page: (setup) => HigherLowerPage(language: language, setup: setup),
      ),
      Game(
        icon: 'cards',
        title: l10n.cardsTitle,
        description: l10n.cardsDesc,
        color: const Color(0xFF0369A1),
        modes: const [
          GameMode.flagCards,
          GameMode.capitalCards,
          GameMode.mapCards,
        ],
        hasContinents: true,
        hasScore: false,
        total: countriesIn,
        page: (setup) => FlashcardsPage(language: language, setup: setup),
      ),
    ];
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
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
                                      thumbIcon:
                                          WidgetStateProperty.resolveWith((
                                            states,
                                          ) {
                                            if (states.contains(
                                              WidgetState.selected,
                                            )) {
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

                      GameGrid(games: _games, onOpen: _open),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
