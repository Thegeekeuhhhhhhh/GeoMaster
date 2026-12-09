/// Neon endpoints, passed at build time with --dart-define.
///
/// Both URLs are public (they are not secrets): access is controlled by
/// Postgres grants and row-level security policies in the database.
class NeonConfig {
  /// Neon Auth base URL, e.g.
  /// https://ep-xxx.neonauth.<region>.aws.neon.tech/<db>/auth
  static const authUrl = String.fromEnvironment('NEON_AUTH_URL');

  /// Neon Data API URL, e.g.
  /// https://ep-xxx.apirest.<region>.aws.neon.tech/<db>/rest/v1
  static const dataApiUrl = String.fromEnvironment('NEON_DATA_API_URL');
}
