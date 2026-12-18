import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:postgrest/postgrest.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import 'auth_service.dart';
import 'database.dart';

Duration? _time(Map<String, dynamic> json) {
  final ms = json['duration_ms'] as int?;
  return ms == null ? null : Duration(milliseconds: ms);
}

class ScoreEntry {
  final String quizType;
  final int score;
  final int total;

  /// Null for the games played before the timer.
  final Duration? time;
  final DateTime playedAt;

  ScoreEntry({
    required this.quizType,
    required this.score,
    required this.total,
    this.time,
    required this.playedAt,
  });

  factory ScoreEntry.fromJson(Map<String, dynamic> json) => ScoreEntry(
    quizType: json['quiz_type'] as String,
    score: json['score'] as int,
    total: json['total'] as int,
    time: _time(json),
    playedAt: DateTime.parse(json['played_at'] as String),
  );
}

class BestScore {
  final String quizType;
  final int bestScore;
  final int total;
  final Duration? time;
  final DateTime updatedAt;

  BestScore({
    required this.quizType,
    required this.bestScore,
    required this.total,
    this.time,
    required this.updatedAt,
  });

  factory BestScore.fromJson(Map<String, dynamic> json) => BestScore(
    quizType: json['quiz_type'] as String,
    bestScore: json['best_score'] as int,
    total: json['total'] as int,
    time: _time(json),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  String get percentage => '${((bestScore / total) * 100).round()}%';
}

/// A player who chose to be on the leaderboard.
class LeaderboardEntry {
  final int rank;
  final String name;
  final int score;
  final int total;
  final Duration? time;
  final DateTime date;
  final bool isMe;

  LeaderboardEntry.fromJson(Map<String, dynamic> json)
    : rank = json['rank'] as int,
      name = json['name'] as String,
      score = json['score'] as int,
      total = json['total'] as int,
      time = _time(json),
      date = DateTime.parse(json['played_on'] as String),
      isMe = json['is_me'] as bool;
}

class ScoreService {
  static final _client = Database.client;

  static const _pendingPrefix = 'pending_score_';

  /// Long enough to sign in, short enough not to give the score of a guest to
  /// the next person who uses the device.
  static const _guestScoreLifetime = Duration(hours: 1);

  /// Keeps a score on the device until [sendPendingScores] saves it. It belongs
  /// to the signed-in player or, for a guest, to the next one who signs in.
  /// Returns its id, for [dropPendingScore].
  static Future<String> keepScore({
    required String quizType, // 'flags' / 'states' / 'capitals'
    required int score,
    required int total,
    required Duration time,
  }) async {
    final random = Random.secure();
    final id = [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_pendingPrefix$id',
      jsonEncode({
        'user_id': AuthService.currentUser?.id,
        'quiz_type': quizType,
        'score': score,
        'total': total,
        // The database refuses longer times: the score must still be saved.
        'duration_ms': time > Duration.zero && time <= const Duration(days: 1)
            ? time.inMilliseconds
            : null,
        'kept_at': DateTime.now().millisecondsSinceEpoch,
      }),
    );
    return id;
  }

  static Future<void> dropPendingScore(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_pendingPrefix$id');
  }

  /// Saves the scores kept for the signed-in player. Returns false if one of
  /// them could not be saved: it stays on the device for the next call.
  static Future<bool> sendPendingScores() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = AuthService.currentUser?.id;
    var allSaved = true;

    for (final key in prefs.getKeys().toList()) {
      if (!key.startsWith(_pendingPrefix)) continue;
      final json = prefs.getString(key);
      if (json == null) continue; // Saved by another call in the meantime.
      final pending = jsonDecode(json) as Map<String, dynamic>;

      if (pending['user_id'] == null) {
        final keptAt = DateTime.fromMillisecondsSinceEpoch(pending['kept_at']);
        if (DateTime.now().difference(keptAt) > _guestScoreLifetime) {
          await prefs.remove(key);
          continue;
        }
        if (userId == null) continue;
        // Written before sending: if that fails, nobody else can get the score.
        pending['user_id'] = userId;
        await prefs.setString(key, jsonEncode(pending));
      }
      if (pending['user_id'] != userId) continue;

      try {
        await _client.from('score_history').insert({
          'user_id': userId,
          'quiz_type': pending['quiz_type'],
          'score': pending['score'],
          'total': pending['total'],
          'duration_ms': pending['duration_ms'],
          'client_id': key.substring(_pendingPrefix.length),
        });
      } catch (e) {
        // 23505: already saved, but the answer never reached the app.
        if (e is! PostgrestException || e.code != '23505') {
          debugPrint('Could not save a score: $e');
          allSaved = false;
          continue;
        }
      }
      await prefs.remove(key);
    }
    return allSaved;
  }

  static Future<List<BestScore>> fetchBestScores() async {
    if (!AuthService.isLoggedIn) {
      return [];
    }

    final data = await _client
        .from('best_scores')
        .select()
        .eq('user_id', AuthService.currentUser!.id);

    return (data as List)
        .map((json) => BestScore.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  static Future<List<ScoreEntry>> fetchHistory({String? quizType}) async {
    if (!AuthService.isLoggedIn) {
      return [];
    }

    var query = _client
        .from('score_history')
        .select()
        .eq('user_id', AuthService.currentUser!.id);

    final data =
        await (quizType != null ? query.eq('quiz_type', quizType) : query)
            .order('played_at', ascending: false)
            .limit(20);

    return (data as List)
        .map((json) => ScoreEntry.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// The 50 best players, then the signed-in one if they are lower.
  static Future<List<LeaderboardEntry>> fetchLeaderboard(
    String quizType,
  ) async {
    final data = await _client.rpc('leaderboard', params: {'quiz': quizType});
    return (data as List)
        .map((json) => LeaderboardEntry.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Null if the player is not on the leaderboard.
  static Future<String?> fetchPublicName() async {
    if (!AuthService.isLoggedIn) return null;
    final row = await _client
        .from('public_names')
        .select('name')
        .eq('user_id', AuthService.currentUser!.id)
        .maybeSingle();
    return row?['name'] as String?;
  }

  /// Puts the player on the leaderboard, or changes their name there. The
  /// database checks the name, and takes the player from the token.
  static Future<void> setPublicName(String name) async {
    final l10n = AppStrings.current;
    final newName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (newName.isEmpty) throw AuthException(l10n.nameEmpty);
    try {
      await _client.from('public_names').upsert({
        'name': newName,
      }, onConflict: 'user_id');
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '23505' => AuthException(l10n.nameTaken),
        '23514' => AuthException(l10n.nameRefused),
        _ => e,
      };
    }
  }

  static Future<void> leaveLeaderboard() => _client
      .from('public_names')
      .delete()
      .eq('user_id', AuthService.currentUser!.id);
}
