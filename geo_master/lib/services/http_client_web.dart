import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

/// HTTP client used to talk to Neon Auth in the browser.
///
/// `withCredentials` lets the browser send the Neon Auth session cookie,
/// which is what carries the session after a Google redirect sign-in.
http.Client createAuthHttpClient() => BrowserClient()..withCredentials = true;
