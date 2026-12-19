import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/auth_page.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/services/score_service.dart';
import 'package:geo_master/widgets/account_dialog.dart';
import 'package:geo_master/widgets/load_error.dart';
import 'package:geo_master/widgets/profile_page_state.dart' show quizLabel;
import 'package:geo_master/widgets/quiz_timer.dart' show formatTime;

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  /// In the order of the home page.
  static const _quizTypes = [
    'flags',
    'flags_typed',
    'capitals',
    'capitals_typed',
    'countries',
    'countries_map',
    'neighbours',
    'states',
    'states_map',
    'us_capitals',
    'us_capitals_typed',
    'phone_codes',
    'tries',
    'mystery',
    'journey',
    'higher_lower',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: _quizTypes.length,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: AppBar(
          backgroundColor: colorScheme.surface,
          title: Text(
            AppStrings.current.leaderboard,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: BackButton(color: colorScheme.primary),
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final type in _quizTypes) Tab(text: quizLabel(type))],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [for (final type in _quizTypes) _QuizRanking(type)],
          ),
        ),
      ),
    );
  }
}

/// Only exists while its tab is shown, so each visit loads the latest scores.
class _QuizRanking extends StatefulWidget {
  final String quizType;

  const _QuizRanking(this.quizType);

  @override
  State<_QuizRanking> createState() => _QuizRankingState();
}

class _QuizRankingState extends State<_QuizRanking> {
  final l10n = AppStrings.current;

  late var _future = _load();

  Future<(List<LeaderboardEntry>, String?)> _load() => (
    ScoreService.fetchLeaderboard(widget.quizType),
    ScoreService.fetchPublicName(),
  ).wait;

  void _reload() => setState(() {
    _future = _load();
  });

  Future<void> _signIn() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
    );
    if (mounted) _reload();
  }

  Future<void> _chooseName(String? current) async {
    // Not filled with the account name: it can be the start of the email.
    var name = current ?? '';
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => AccountDialog(
        title: current == null ? l10n.joinLeaderboard : l10n.changeName,
        content: (submit) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.publicNameHelp),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: name,
              autofocus: true,
              maxLength: AuthService.maxNameLength,
              decoration: InputDecoration(labelText: l10n.publicName),
              onChanged: (value) => name = value,
              onFieldSubmitted: (_) => submit(),
            ),
          ],
        ),
        confirmLabel: current == null ? l10n.joinLeaderboard : l10n.save,
        onConfirm: () => ScoreService.setPublicName(name),
      ),
    );
    if (done == true && mounted) _reload();
  }

  Future<void> _leave() async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => AccountDialog(
        title: l10n.leaveLeaderboard,
        content: (_) => Text(l10n.leaveLeaderboardWarning),
        confirmLabel: l10n.leaveLeaderboard,
        onConfirm: ScoreService.leaveLeaderboard,
      ),
    );
    if (done == true && mounted) _reload();
  }

  Widget _membership(String? publicName) {
    final (text, actions) = switch (publicName) {
      _ when !AuthService.isLoggedIn => (
        l10n.signInToJoin,
        [FilledButton(onPressed: _signIn, child: Text(l10n.signIn))],
      ),
      null => (
        l10n.notOnLeaderboard,
        [
          FilledButton(
            onPressed: () => _chooseName(null),
            child: Text(l10n.joinLeaderboard),
          ),
        ],
      ),
      _ => (
        l10n.appearingAs.replaceFirst('{name}', publicName),
        [
          TextButton(
            onPressed: () => _chooseName(publicName),
            child: Text(l10n.changeName),
          ),
          TextButton(onPressed: _leave, child: Text(l10n.leaveLeaderboard)),
        ],
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Read out when it changes: after joining, renaming or leaving.
        Semantics(liveRegion: true, child: Text(text)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: actions),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        debugPrint('Leaderboard could not be loaded: ${snapshot.error}');
        return LoadError(l10n: l10n, onRetry: _reload);
      }
      final (entries, publicName) = snapshot.data!;
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _membership(publicName),
              if (entries.isEmpty)
                Text(l10n.leaderboardEmpty)
              else
                for (final entry in entries) _EntryTile(entry),
            ],
          ),
        ),
      );
    },
  );
}

class _EntryTile extends StatelessWidget {
  final LeaderboardEntry entry;

  const _EntryTile(this.entry);

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.current;
    final colorScheme = Theme.of(context).colorScheme;
    final color = entry.isMe
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface;
    final small = TextStyle(fontSize: 13, color: color);
    final bold = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: color,
    );
    final name = entry.isMe ? '${entry.name} (${l10n.you})' : entry.name;
    final score = '${entry.score}/${entry.total}';
    final time = entry.time == null ? null : formatTime(entry.time!);
    final date = MaterialLocalizations.of(context).formatShortDate(entry.date);

    return Semantics(
      container: true,
      label: [
        '${l10n.rank}: ${entry.rank}',
        name,
        '${l10n.score}: $score',
        if (time != null) '${l10n.time}: $time',
        date,
      ].join(', '),
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: entry.isMe
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: entry.isMe
              ? Border.all(color: colorScheme.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            Text('${entry.rank}', style: bold),
            const SizedBox(width: 16),
            Expanded(
              // The score goes below the name if both are too wide.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: bold.copyWith(fontSize: 15)),
                      Text(date, style: small),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(score, style: bold),
                      if (time != null) Text(time, style: small),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
