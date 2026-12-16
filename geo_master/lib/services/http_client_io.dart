import 'package:http/http.dart' as http;

/// HTTP client used to talk to Neon Auth on mobile and desktop.
http.Client createAuthHttpClient() => http.Client();

/// Only the web app has an address bar.
void clearUrlQuery() {}
