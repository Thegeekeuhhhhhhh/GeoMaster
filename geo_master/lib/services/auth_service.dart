import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../l10n/app_strings.dart';
import 'database.dart';
import 'http_client_factory.dart';

/// The signed-in user, as returned by Neon Auth.
class AuthUser {
  final String id;
  final String email;
  final String? name;

  const AuthUser({required this.id, required this.email, this.name});

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    email: (json['email'] as String?) ?? '',
    name: json['name'] as String?,
  );
}

class AuthException implements Exception {
  /// Shown to the player, in their language.
  final String message;

  /// The error code of Neon Auth, if any.
  final String? code;
  const AuthException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Sign-in with Neon Auth (managed Better Auth) over its REST API.
///
/// Flow:
///  1. sign-in / sign-up returns an opaque session token, kept on the device.
///  2. That token is sent as `Authorization: Bearer` to Neon Auth.
///  3. GET /token exchanges it for a short-lived JWT (about 15 min), which the
///     Data API checks; RLS policies read the user id from it (auth.uid()).
///  4. Signed-out visitors get an anonymous JWT from GET /token/anonymous,
///     which can only read the public reference tables.
class AuthService {
  static const _sessionKey = 'neon_auth_session_token';

  /// Added to the URL by Neon Auth after an OAuth redirect; sending it back
  /// with get-session is what opens the session.
  static const _verifierParam = 'neon_auth_session_verifier';

  /// Enough for a name on one line. Neon Auth itself has no limit.
  static const maxNameLength = 30;

  static final http.Client _http = createAuthHttpClient();
  static final _controller = StreamController<AuthUser?>.broadcast();

  static AuthUser? _user;
  static String? _sessionToken;
  static String? _jwt;
  static DateTime? _jwtExpiry;
  static Future<String?>? _pendingToken;
  static String? _anonJwt;
  static DateTime? _anonJwtExpiry;
  static Future<String?>? _pendingAnonToken;

  static AuthUser? get currentUser => _user;
  static bool get isLoggedIn => _user != null;

  /// Set when the app was opened from a password reset link; empty if that
  /// link no longer works.
  static String? resetToken;

  /// Emits the current user (or null) whenever the auth state changes.
  static Stream<AuthUser?> get authStateStream => _controller.stream;

  /// Restores the previous session, if any. Call once before runApp.
  static Future<void> initialize() async {
    if (kIsWeb) {
      resetToken = resetTokenFrom(Uri.base);
      // It gives access to the account: not in the address bar or history.
      if (resetToken != null) clearUrlQuery();
    }
    final prefs = await SharedPreferences.getInstance();
    _sessionToken = prefs.getString(_sessionKey);
    try {
      await _restoreSession();
    } catch (e) {
      // Offline or Neon Auth unreachable: start signed out, keep the token
      // so the next launch can try again.
      debugPrint('Neon Auth: could not restore session: $e');
    }
  }

  /// Neon Auth adds `token` to the URL, or `error` for a used or old link.
  @visibleForTesting
  static String? resetTokenFrom(Uri url) =>
      url.queryParameters['token'] ??
      (url.queryParameters['error'] == 'INVALID_TOKEN' ? '' : null);

  static Future<void> signUpWithEmail(String email, String password) async {
    final res = await _http.post(
      _uri('/sign-up/email'),
      headers: _headers,
      body: jsonEncode({
        // Better Auth requires a display name; default to the e-mail prefix.
        'name': email.split('@').first,
        'email': email,
        'password': password,
      }),
    );
    final body = _decodeOrThrow(res);
    final token = body['token'] as String?;
    if (token == null) {
      throw AuthException(AppStrings.current.confirmEmail);
    }
    await _setSignedIn(AuthUser.fromJson(body['user']), token);
  }

  static Future<void> signInWithEmail(String email, String password) async {
    final res = await _http.post(
      _uri('/sign-in/email'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = _decodeOrThrow(res);
    await _setSignedIn(
      AuthUser.fromJson(body['user']),
      body['token'] as String?,
    );
  }

  /// Redirects the browser to [provider] (`google`, `github` or `discord`). When it sends
  /// the user back to the app, [initialize] picks up the new session.
  static Future<void> signInWithProvider(String provider) async {
    if (!kIsWeb) {
      throw AuthException(AppStrings.current.webOnly);
    }
    final res = await _http.post(
      _uri('/sign-in/social'),
      headers: _headers,
      body: jsonEncode({'provider': provider, 'callbackURL': _appUrl}),
    );
    final body = _decodeOrThrow(res);
    final url = body['url'] as String?;
    if (url == null) {
      throw AuthException(AppStrings.current.signInFailed);
    }
    await launchUrl(Uri.parse(url), webOnlyWindowName: '_self');
  }

  /// Sends a reset link. Succeeds even if no account uses [email], so that
  /// nobody can find out who has an account.
  static Future<void> requestPasswordReset(String email) async {
    final res = await _http.post(
      _uri('/request-password-reset'),
      headers: _headers,
      body: jsonEncode({'email': email, 'redirectTo': _appUrl}),
    );
    _decodeOrThrow(res, fallback: AppStrings.current.genericError);
  }

  static Future<void> resetPassword(String token, String newPassword) async {
    final res = await _http.post(
      _uri('/reset-password'),
      headers: _headers,
      body: jsonEncode({'token': token, 'newPassword': newPassword}),
    );
    _decodeOrThrow(res, fallback: AppStrings.current.genericError);
  }

  static Future<void> updateName(String name) async {
    final l10n = AppStrings.current;
    final user = _user!;
    final newName = name.trim().characters.take(maxNameLength).toString();
    if (newName.isEmpty) throw AuthException(l10n.nameEmpty);
    final res = await _http.post(
      _uri('/update-user'),
      headers: _headers,
      body: jsonEncode({'name': newName}),
    );
    _decodeOrThrow(res, fallback: l10n.genericError);
    _user = AuthUser(id: user.id, email: user.email, name: newName);
    _controller.add(_user);
  }

  /// Neon Auth has no endpoint for this: see delete_my_account in
  /// neon/schema.sql, which also deletes the scores.
  static Future<void> deleteAccount() async {
    // Without params, the client sends `null`, which the Data API refuses.
    await Database.client.rpc('delete_my_account', params: const {});
    await signOut();
  }

  static Future<void> signOut() async {
    try {
      await _http.post(_uri('/sign-out'), headers: _headers, body: '{}');
    } catch (_) {
      // Sign out locally even if the server can't be reached.
    }
    await _setSignedOut();
  }

  /// A valid JWT for the Data API.
  ///
  /// Signed in: a user token (role `authenticated`, RLS sees the user id).
  /// Signed out: an anonymous token (role `anonymous`), which only lets the
  /// app read the public reference tables. The Data API rejects requests
  /// without any token, so one is always needed.
  static Future<String?> accessToken() {
    final anonymous = _user == null;
    final expiry = anonymous ? _anonJwtExpiry : _jwtExpiry;
    final cached = anonymous ? _anonJwt : _jwt;
    if (cached != null &&
        expiry != null &&
        DateTime.now().isBefore(expiry.subtract(const Duration(seconds: 30)))) {
      return Future.value(cached);
    }
    // Share one refresh between concurrent requests.
    if (anonymous) {
      return _pendingAnonToken ??= _fetchAnonymousToken().whenComplete(
        () => _pendingAnonToken = null,
      );
    }
    return _pendingToken ??= _fetchToken().whenComplete(
      () => _pendingToken = null,
    );
  }

  static Future<String?> _fetchToken() async {
    final res = await _http.get(_uri('/token'), headers: _headers);
    if (res.statusCode == 401) {
      await _setSignedOut();
      return _fetchAnonymousToken();
    }
    final body = _decodeOrThrow(res);
    final jwt = body['token'] as String;
    _jwt = jwt;
    _jwtExpiry = _readExpiry(jwt);
    return jwt;
  }

  static Future<String?> _fetchAnonymousToken() async {
    final res = await _http.get(_uri('/token/anonymous'));
    final body = _decodeOrThrow(res);
    final jwt = body['token'] as String;
    _anonJwt = jwt;
    _anonJwtExpiry = _readExpiry(jwt);
    return jwt;
  }

  static Future<void> _restoreSession() async {
    final verifier = kIsWeb ? Uri.base.queryParameters[_verifierParam] : null;
    var res = await _http.get(
      _uri('/get-session').replace(
        queryParameters: verifier == null ? null : {_verifierParam: verifier},
      ),
      headers: _headers,
    );
    // Single use, and it must not stay in the address bar or history.
    if (verifier != null) {
      clearUrlQuery();
      // A bad or reused verifier must not end an existing session.
      if (res.statusCode != 200) {
        res = await _http.get(_uri('/get-session'), headers: _headers);
      }
    }
    if (res.statusCode != 200 || res.body.isEmpty || res.body == 'null') {
      await _setSignedOut();
      return;
    }
    final body = jsonDecode(res.body);
    if (body is! Map<String, dynamic> || body['user'] == null) {
      await _setSignedOut();
      return;
    }
    final session = body['session'];
    final token = session is Map<String, dynamic>
        ? session['token'] as String?
        : null;
    await _setSignedIn(AuthUser.fromJson(body['user']), token ?? _sessionToken);
  }

  static Future<void> _setSignedIn(AuthUser user, String? sessionToken) async {
    _user = user;
    _jwt = null;
    _jwtExpiry = null;
    if (sessionToken != null) {
      _sessionToken = sessionToken;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, sessionToken);
    }
    _controller.add(_user);
  }

  static Future<void> _setSignedOut() async {
    final wasSignedIn = _user != null;
    _user = null;
    _sessionToken = null;
    _jwt = null;
    _jwtExpiry = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    if (wasSignedIn) _controller.add(null);
  }

  static String get _appUrl => Uri.base.resolve(Uri.base.path).toString();

  static Uri _uri(String path) => Uri.parse('${NeonConfig.authUrl}$path');

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_sessionToken != null) 'Authorization': 'Bearer $_sessionToken',
  };

  static Map<String, dynamic> _decodeOrThrow(
    http.Response res, {
    String? fallback,
  }) {
    final l10n = AppStrings.current;
    Object? body;
    try {
      body = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      body = null;
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      // Better Auth writes its messages in English only, but its codes are stable.
      final code = body is Map<String, dynamic> ? body['code'] : null;
      debugPrint('Neon Auth: HTTP ${res.statusCode}, code $code');
      throw AuthException(switch (code) {
        'INVALID_EMAIL_OR_PASSWORD' => l10n.wrongCredentials,
        'USER_ALREADY_EXISTS' ||
        'USER_ALREADY_EXISTS_USE_ANOTHER_EMAIL' => l10n.accountExists,
        'PASSWORD_TOO_SHORT' => l10n.passwordTooShort,
        'INVALID_EMAIL' || 'VALIDATION_ERROR' => l10n.invalidEmail,
        'INVALID_TOKEN' => l10n.linkExpired,
        'EMAIL_NOT_VERIFIED' => l10n.confirmEmail,
        _ => fallback ?? l10n.signInFailed,
      }, code: code is String ? code : null);
    }
    if (body is! Map<String, dynamic>) {
      throw AuthException(fallback ?? l10n.signInFailed);
    }
    return body;
  }

  static DateTime? _readExpiry(String jwt) {
    try {
      final payload = jwt.split('.')[1];
      final json = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(payload))),
      );
      final exp = json['exp'] as int;
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    } catch (_) {
      return null;
    }
  }
}
