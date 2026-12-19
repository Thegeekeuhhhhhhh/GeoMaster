import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/pages/flags_quiz_page.dart';
import 'package:geo_master/services/country_service.dart';
import 'package:geo_master/services/quiz_choices.dart';
import 'package:geo_master/widgets/answer_choices.dart';
import 'package:geo_master/widgets/game_icon.dart';
import 'package:geo_master/widgets/auth_gate.dart';

class FlagsQuizPageState extends State<FlagsQuizPage> {
  // The home page only opens the quiz once the countries are loaded.
  final List<Country> _allCountries = CountryService.memory!;
  List<Country> _quizPool = [];
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  List<Country> _choices = [];

  final Random _random = Random();
  static const int _quizSize = 20;

  late final l10n = AppStrings.of(widget.language);

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    final pool = List<Country>.from(_allCountries.where((c) => c.isPlayable))
      ..shuffle(_random);
    setState(() {
      _quizPool = pool.take(_quizSize).toList();
      _currentIndex = 0;
      _score = 0;
      _answered = false;
      _selectedAnswer = null;
    });
    _buildChoices();
  }

  Country get _current => _quizPool[_currentIndex];

  void _buildChoices() {
    _choices = buildChoices(_current, _allCountries, _random);
  }

  void _selectAnswer(int index) {
    if (_answered) {
      return;
    }
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (_choices[index].cca3 == _current.cca3) {
        _score++;
      }
    });
  }

  Future<void> _next() async {
    if (_currentIndex < _quizPool.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selectedAnswer = null;
        _buildChoices();
      });
    } else {
      await saveScoreWithAuthGate(
        context: context,
        quizType: 'flags',
        score: _score,
        total: _quizPool.length,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        leading: BackButton(color: colorScheme.primary),
        title: Text(
          l10n.quizTitle,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1} / ${_quizPool.length}',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _buildQuiz(colorScheme),
    );
  }

  Widget _buildQuiz(ColorScheme colorScheme) {
    final progress = (_currentIndex + 1) / _quizPool.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(colorScheme.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${l10n.score}: $_score',
            textAlign: TextAlign.right,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 24),

          // Flag image
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                _current.flagLink,
                semanticLabel: l10n.quizQuestion,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, progress) {
                  if (progress == null) {
                    return child;
                  }
                  return Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  );
                },
                errorBuilder: (_, _, _) =>
                    const Center(child: GameIcon('flags', height: 72)),
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text(
            l10n.quizQuestion,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),

          AnswerChoices(
            labels: [for (final c in _choices) c.nameIn(widget.language)],
            correctIndex: _choices.indexOf(_current),
            selectedIndex: _selectedAnswer,
            onSelected: _selectAnswer,
            l10n: l10n,
          ),
          const SizedBox(height: 16),

          if (_answered)
            ElevatedButton(
              autofocus: true,
              onPressed: _next,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                _currentIndex < _quizPool.length - 1
                    ? l10n.next
                    : l10n.seeResults,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
