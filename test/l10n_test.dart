import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/config/strings.dart';

Map<String, Object?> arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

Set<String> keys(Map<String, Object?> arb) => {
  for (final key in arb.keys)
    if (!key.startsWith('@')) key,
};

Set<String> placeholders(Object? text) => {
  for (final match in RegExp(r'\{(\w+)\}').allMatches(text! as String))
    match[1]!,
};

void main() {
  tearDown(() => S.use('uk'));

  test('набори ключів і параметрів uk та en збігаються', () {
    final uk = arb('uk');
    final en = arb('en');
    expect(keys(en), keys(uk));
    for (final key in keys(uk)) {
      expect(placeholders(en[key]), placeholders(uk[key]), reason: key);
    }
  });

  test('мова перемикається, а переклад із бази перекриває вбудований', () {
    expect(S.signIn, 'Увійти');
    S.use('en');
    expect(S.signIn, 'Sign in');
    S.use('en', {'signIn': 'Log in', 'welcomeBack': 'Hi {name}'});
    expect(S.signIn, 'Log in');
    expect(S.welcomeBack('Ann'), 'Hi Ann');
    // Ключа в базі немає — вбудований рядок; невідома мова — українська.
    expect(S.password, 'Password');
    S.use('de');
    expect(S.signIn, 'Увійти');
  });
}
