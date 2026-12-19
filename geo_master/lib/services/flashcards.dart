import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// What the player knows of a deck, kept on the device (Leitner system): each
/// time a card is known it comes back later, and a missed one starts again.
class Flashcards {
  /// After how many days a card comes back, by how often it was known.
  static const _days = [0, 1, 3, 7, 14, 30];

  final SharedPreferences _prefs;
  final String _key;

  /// By card: how often it was known in a row, and the day it comes back.
  final Map<String, (int, int)> _cards;

  Flashcards._(this._prefs, this._key, this._cards);

  static Future<Flashcards> load(String deck) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'flashcards_$deck';
    final cards = <String, (int, int)>{};
    try {
      final json = jsonDecode(prefs.getString(key) ?? '{}') as Map;
      for (final MapEntry(key: card, value: [int known, int day])
          in json.entries) {
        cards[card] = (known.clamp(0, _days.length - 1), day);
      }
    } catch (_) {
      // Unreadable: the player starts again.
    }
    return Flashcards._(prefs, key, cards);
  }

  static int dayOf(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// [count] of the [cards] to learn now: those to review first, then new ones,
  /// then those that would come back the soonest.
  List<String> pick(
    Iterable<String> cards,
    int count, {
    required int today,
    required Random random,
  }) {
    int order(String card) => switch (_cards[card]) {
      null => today + 1,
      (_, final day) when day <= today => day,
      (_, final day) => day + 1,
    };
    final sorted = cards.toList()..shuffle(random);
    sorted.sort((a, b) => order(a).compareTo(order(b)));
    return sorted.take(count).toList();
  }

  Future<void> answer(String card, {required bool known, required int today}) {
    final times = known
        ? min((_cards[card]?.$1 ?? 0) + 1, _days.length - 1)
        : 0;
    _cards[card] = (times, today + _days[times]);
    return _prefs.setString(
      _key,
      jsonEncode({
        for (final MapEntry(key: card, value: (known, day)) in _cards.entries)
          card: [known, day],
      }),
    );
  }
}
