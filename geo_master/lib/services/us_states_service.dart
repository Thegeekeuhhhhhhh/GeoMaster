import 'package:geo_master/models/us_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geo_master/services/cached_table.dart';

class USStatesService {
  static const _cacheUSStateKey = 'us_states_cache';
  static const _tsKey = 'us_states_cache_timestamp';

  static List<USState>? memory;

  static Future<List<USState>> fetchAll() async {
    if (memory != null) {
      return memory!;
    }

    final states = await fetchCachedTable(
      'us_states_data',
      cacheKey: _cacheUSStateKey,
      timestampKey: _tsKey,
      fromJson: USState.fromJson,
    );
    states.sort((a, b) => a.name.compareTo(b.name));
    return memory = states;
  }

  static Future<void> clearCache() async {
    memory = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheUSStateKey);
    await prefs.remove(_tsKey);
  }
}
