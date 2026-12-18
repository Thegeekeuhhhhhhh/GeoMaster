import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geo_master/services/database.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _cacheTtl = Duration(days: 2);

/// Reads a whole public table, kept on the device for 2 days. An older copy is
/// only used when the server can't be reached.
Future<List<T>> fetchCachedTable<T>(
  String table, {
  required String cacheKey,
  required String timestampKey,
  required T Function(Map<String, dynamic>) fromJson,
}) async {
  final prefs = await SharedPreferences.getInstance();
  List<T> parse(List<dynamic> data) {
    if (data.isEmpty) throw FormatException('$table is empty');
    return [for (final json in data) fromJson(json as Map<String, dynamic>)];
  }

  List<T>? rows;
  try {
    final raw = prefs.getString(cacheKey);
    if (raw != null) {
      rows = parse(jsonDecode(raw) as List<dynamic>);
      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(prefs.getInt(timestampKey) ?? 0),
      );
      if (age < _cacheTtl) return rows;
    }
  } catch (e) {
    debugPrint('Unreadable $table cache: $e');
  }

  try {
    rows = parse(await Database.client.from(table).select());
    await prefs.setString(cacheKey, jsonEncode(rows));
    await prefs.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch);
  } catch (e) {
    debugPrint('Could not refresh $table: $e');
    // The rows may still be usable: an old copy, or new ones that don't fit in
    // the device's storage.
    if (rows == null) rethrow;
  }
  return rows;
}
