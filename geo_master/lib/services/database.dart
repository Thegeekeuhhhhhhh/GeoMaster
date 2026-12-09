import 'package:http/http.dart' as http;
import 'package:postgrest/postgrest.dart';

import '../config.dart';
import 'auth_service.dart';

/// Adds a Neon Auth JWT to every Data API request: the user's token when
/// signed in, an anonymous token otherwise (the `anonymous` role can only read
/// the public reference tables countries_data and us_states_data).
class _NeonAuthHttpClient extends http.BaseClient {
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final token = await AuthService.accessToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    return _inner.send(request);
  }
}

/// Client for the Neon Data API (PostgREST-compatible, same query syntax as
/// the Supabase client: from(), select(), eq(), upsert(), ...).
class Database {
  static final PostgrestClient client = PostgrestClient(
    NeonConfig.dataApiUrl,
    httpClient: _NeonAuthHttpClient(),
  );
}
