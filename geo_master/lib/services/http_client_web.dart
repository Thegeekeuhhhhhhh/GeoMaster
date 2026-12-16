import 'dart:js_interop';

import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

/// HTTP client used to talk to Neon Auth in the browser.
///
/// `withCredentials` lets the browser send the Neon Auth session cookie,
/// which is what carries the session after an OAuth redirect sign-in.
http.Client createAuthHttpClient() => BrowserClient()..withCredentials = true;

@JS('history.replaceState')
external void _replaceState(JSAny? state, String title, String url);

/// Drops the query string from the address bar without reloading the page.
void clearUrlQuery() => _replaceState(null, '', Uri.base.path);
