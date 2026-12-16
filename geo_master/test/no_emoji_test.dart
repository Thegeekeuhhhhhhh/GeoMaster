import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_master/enums/app_language.dart';

void main() {
  test('the app shows drawn icons, never emojis', () {
    final emoji = RegExp(
      r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]',
      unicode: true,
    );
    final files = Directory('lib').listSync(recursive: true).whereType<File>();
    expect([
      for (final f in files)
        if (emoji.hasMatch(f.readAsStringSync())) f.path,
    ], isEmpty);
  });

  test('every language has a flag', () {
    for (final language in AppLanguage.values) {
      final file = File('assets/icons/${language.flagIcon}.svg');
      expect(file.existsSync(), isTrue, reason: file.path);
    }
  });
}
