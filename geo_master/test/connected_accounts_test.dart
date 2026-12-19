import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/widgets/connected_accounts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final l10n = AppStrings.of(AppLanguage.english);
  final requests = <http.Request>[];
  var accounts = <String>[];
  var verified = false;

  Future<http.Response> server(http.Request request) async {
    final endpoint = request.url.path.split('/').last;
    requests.add(request);
    http.Response refuse(int status, String code) =>
        http.Response('{"code":"$code"}', status);
    final body = request.body.isEmpty ? null : jsonDecode(request.body) as Map;
    switch (endpoint) {
      case 'email':
        return http.Response(
          '{"user":{"id":"u","email":"a@b.c"},"token":"t"}',
          200,
        );
      case 'list-accounts':
        return http.Response(
          jsonEncode([
            for (final a in accounts) {'providerId': a, 'accountId': 'id-$a'},
          ]),
          200,
        );
      case 'link-social':
        return verified
            ? http.Response('{"url":"https://example.com"}', 200)
            : refuse(403, 'EMAIL_NOT_VERIFIED');
      case 'verify-email':
        if (body!['otp'] != '123456') return refuse(400, 'INVALID_OTP');
        verified = true;
      case 'unlink-account':
        accounts.remove(body!['providerId']);
    }
    return http.Response('{"status":true}', 200);
  }

  Iterable<Object?> sentTo(String endpoint) => requests
      .where((r) => r.url.path.endsWith('/$endpoint'))
      .map((r) => jsonDecode(r.body));

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // The static HTTP client is created on first use, so do it in the zone.
    await http.runWithClient(
      () => AuthService.signInWithEmail('a@b.c', 'password'),
      () => MockClient(server),
    );
  });

  setUp(() {
    requests.clear();
    verified = false;
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          child: const Scaffold(
            body: SingleChildScrollView(child: ConnectedAccounts()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('connecting asks to confirm the email first', (tester) async {
    accounts = ['credential'];
    await open(tester);
    expect(find.text(l10n.connect), findsNWidgets(3));
    await tester.tap(find.text(l10n.connect).first);
    await tester.pumpAndSettle();
    expect(sentTo('send-verification-otp'), [
      {'email': 'a@b.c', 'type': 'email-verification'},
    ]);

    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.text(l10n.continueButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.wrongCode), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' 123456 ');
    await tester.tap(find.text(l10n.continueButton));
    await tester.pumpAndSettle();
    expect(sentTo('link-social'), hasLength(2));
    final link = sentTo('link-social').last! as Map;
    expect(link['provider'], 'google');
    expect(link['callbackURL'], endsWith('?linked=google'));
    // The tests don't run in a browser, which would leave the app here.
    expect(find.text(l10n.webOnly), findsOneWidget);
  });

  testWidgets('disconnecting keeps a way to sign in', (tester) async {
    accounts = ['google', 'github'];
    await open(tester);
    await tester.tap(find.text(l10n.disconnect).first);
    await tester.pumpAndSettle();
    expect(find.text('Disconnect Google?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, l10n.disconnect));
    await tester.pumpAndSettle();
    expect(sentTo('unlink-account'), [
      {'providerId': 'google', 'accountId': 'id-google'},
    ]);
    expect(find.text(l10n.disconnect), findsNothing);
    expect(find.text(l10n.onlySignIn), findsOneWidget);
    expect(find.text(l10n.connect), findsNWidgets(2));
  });

  testWidgets('fits a small phone with text at 200%', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    accounts = ['google'];
    await open(tester, textScale: 2);
    expect(tester.takeException(), isNull);
  });

  test('tells how the link went', () {
    String? message(String query) =>
        AuthService.linkMessageFrom(Uri.parse('https://a.b/?$query'));
    expect(message(''), isNull);
    expect(message('linked=evil'), isNull);
    expect(message('error=INVALID_TOKEN'), isNull);
    expect(message('linked=github'), 'GitHub is now connected.');
    expect(
      message('linked=github&error=account_already_linked_to_different_user'),
      contains('another GeoMaster account'),
    );
    expect(
      message("linked=discord&error=email_doesn't_match"),
      contains('same email'),
    );
    expect(message('linked=google&error=x'), contains('not connected'));
  });

  test('every language names the provider', () {
    for (final lang in AppLanguage.values) {
      final l10n = AppStrings.of(lang);
      for (final text in [
        l10n.accountConnected,
        l10n.linkUsed,
        l10n.linkEmailMismatch,
        l10n.linkFailed,
        l10n.disconnectQuestion,
        l10n.disconnectWarning,
      ]) {
        expect(text, contains('{name}'), reason: lang.name);
      }
      expect(l10n.verifyEmailHelp, contains('{email}'), reason: lang.name);
    }
  });
}
