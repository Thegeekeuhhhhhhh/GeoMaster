import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/pages/privacy_page.dart';
import 'package:geo_master/pages/profile_page.dart';
import 'package:geo_master/services/score_service.dart';
import '../services/auth_service.dart';
import 'account_dialog.dart';
import 'connected_accounts.dart';
import 'game_icon.dart';
import 'load_error.dart';
import 'quiz_timer.dart';
import 'status_colors.dart';

String quizLabel(String quizType) {
  final l10n = AppStrings.current;
  String mode(String title, String mode) => '$title – $mode';
  return switch (quizType) {
    'flags_typed' => mode(l10n.flagsTitle, l10n.modeType),
    'capitals_typed' => mode(l10n.capitalsTitle, l10n.modeType),
    'us_capitals_typed' => mode(l10n.usCapitalsTitle, l10n.modeType),
    'countries_map' => mode(l10n.mapGuessTitle, l10n.modeMap),
    'states_map' => mode(l10n.usTitle, l10n.modeMap),
    'flags' => l10n.flagsTitle,
    'capitals' => l10n.capitalsTitle,
    'states' => l10n.usTitle,
    'countries' => l10n.mapGuessTitle,
    'neighbours' => l10n.neighboursTitle,
    'us_capitals' => l10n.usCapitalsTitle,
    'phone_codes' => l10n.phoneCodesTitle,
    'tries' => l10n.triesTitle,
    'mystery' => l10n.mysteryTitle,
    'journey' => l10n.journeyTitle,
    'higher_lower' => l10n.higherTitle,
    _ => quizType,
  };
}

class ProfilePageState extends State<ProfilePage> {
  List<BestScore> _bestScores = [];
  List<ScoreEntry> _history = [];
  bool _loading = true;
  bool _failed = false;

  final l10n = AppStrings.current;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final best = await ScoreService.fetchBestScores();
      final history = await ScoreService.fetchHistory();
      if (!mounted) return;
      setState(() {
        _bestScores = best;
        _history = history;
      });
    } catch (e) {
      debugPrint('Scores could not be loaded: $e');
      if (!mounted) return;
      setState(() => _failed = true);
    }
    setState(() => _loading = false);
  }

  Future<void> _logout() async {
    await AuthService.signOut();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  String? get _name {
    final name = AuthService.currentUser?.name?.trim() ?? '';
    return name.isEmpty ? null : name;
  }

  Future<void> _changeName() async {
    var name = _name ?? '';
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => AccountDialog(
        title: l10n.changeName,
        content: (submit) => TextFormField(
          initialValue: name,
          autofocus: true,
          maxLength: AuthService.maxNameLength,
          decoration: InputDecoration(labelText: l10n.playerName),
          onChanged: (value) => name = value,
          onFieldSubmitted: (_) => submit(),
        ),
        confirmLabel: l10n.save,
        onConfirm: () => AuthService.updateName(name),
      ),
    );
    if (done == true && mounted) setState(() {});
  }

  Future<void> _deleteAccount() async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => AccountDialog(
        title: l10n.deleteAccount,
        content: (_) => Text(l10n.deleteAccountWarning),
        confirmLabel: l10n.deleteAccount,
        destructive: true,
        onConfirm: AuthService.deleteAccount,
      ),
    );
    if (done != true || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        title: Text(
          l10n.myProfile,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: BackButton(color: colorScheme.primary),
        actions: [
          // An icon: the translated text is too wide for a phone at 200%.
          IconButton(
            onPressed: _logout,
            tooltip: l10n.signOut,
            icon: Icon(Icons.logout, color: colorScheme.error),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: colorScheme.primary))
          : _failed
          ? LoadError(l10n: l10n, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // User info
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colorScheme.onPrimary.withOpacity(
                            0.15,
                          ),
                          radius: 28,
                          child: Icon(
                            Icons.person,
                            color: colorScheme.onPrimary,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _name ?? l10n.explorer,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AuthService.currentUser?.email ?? '',
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _changeName,
                          tooltip: l10n.changeName,
                          icon: Icon(Icons.edit, color: colorScheme.onPrimary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Best scores
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.bestScores,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_bestScores.isEmpty)
                    Text(
                      l10n.noScores,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    )
                  else
                    ..._bestScores.map((s) => _BestScoreCard(score: s)),

                  const SizedBox(height: 28),

                  // History
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.recentAttempts,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_history.isEmpty)
                    Text(
                      l10n.noAttempts,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    )
                  else
                    ..._history.map((e) => _HistoryTile(entry: e)),

                  const SizedBox(height: 28),
                  const ConnectedAccounts(),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PrivacyPage()),
                    ),
                    child: Text(l10n.privacy),
                  ),
                  TextButton(
                    onPressed: _deleteAccount,
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.error,
                    ),
                    child: Text(l10n.deleteAccount),
                  ),
                ],
              ),
            ),
    );
  }
}

class _BestScoreCard extends StatelessWidget {
  final BestScore score;

  const _BestScoreCard({required this.score});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final pct = score.bestScore / score.total;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          GameIcon(score.quizType, height: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quizLabel(score.quizType),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 6,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation(
                      colorScheme.forScore(pct),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${score.bestScore}/${score.total}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: colorScheme.primary,
                ),
              ),
              if (score.time != null) _TimeText(score.time!),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeText extends StatelessWidget {
  final Duration time;

  const _TimeText(this.time);

  @override
  Widget build(BuildContext context) => Text(
    formatTime(time),
    semanticsLabel: '${AppStrings.current.time}: ${formatTime(time)}',
    style: TextStyle(
      fontSize: 13,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _HistoryTile extends StatelessWidget {
  final ScoreEntry entry;

  const _HistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final pct = (entry.score / entry.total * 100).round();
    final date = MaterialLocalizations.of(
      context,
    ).formatShortDate(entry.playedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GameIcon(entry.quizType, height: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quizLabel(entry.quizType),
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.score}/${entry.total} ($pct%)',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: colorScheme.forScore(pct / 100),
                ),
              ),
              if (entry.time != null) _TimeText(entry.time!),
            ],
          ),
        ],
      ),
    );
  }
}
