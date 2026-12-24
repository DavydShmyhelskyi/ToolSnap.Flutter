import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/config/strings.dart';

void main() {
  final codes = (jsonDecode(
    File('lib/l10n/error_codes.json').readAsStringSync(),
  ) as List<Object?>).cast<String>();

  tearDown(() => S.use('uk'));

  test('кожен код відмови сервера має текст обома мовами', () {
    expect(codes.length, greaterThan(300));
    for (final language in ['uk', 'en']) {
      S.use(language);
      for (final code in codes) {
        final text = S.serverError(code, null, {
          'list': 'front',
          'sides': '',
          'max': '1',
        });
        expect(text, isNotNull, reason: '$language: $code');
        expect(text, isNotEmpty, reason: '$language: $code');
      }
    }
  });

  test('тіло відмови API показується мовою користувача', () {
    S.use('en');
    final body = jsonEncode({
      'code': 'photo_missing_sides',
      'params': {'list': 'front, dashboard'},
      'message': 'Бракує фото: спереду, панель з пробігом чи мотогодинами.',
    });

    expect(
      S.serverErrorBody(body),
      'Missing photos: front, dashboard with mileage or engine hours.',
    );
  });

  test('відмова через поля називає кожне поле й причину', () {
    String? refusal(List<Object?>? fields) => S.serverErrorBody(
      jsonEncode({
        'code': 'validation_failed',
        'message': 'Validation failed',
        'fields': ?fields,
      }),
    );
    S.use('uk');

    expect(
      refusal([
        {
          'field': 'title',
          'rule': 'too_long',
          'params': {'max': '100'},
        },
        {
          'field': 'latitude',
          'rule': 'range',
          'params': {'min': '-90', 'max': '90'},
        },
        {
          'field': 'price',
          'rule': 'range',
          'params': {'min': '0'},
        },
        {'field': 'takenDetectedToolId', 'rule': 'required'},
      ]),
      '«Назва» — не більше 100 символів; «Широта» — від -90 до 90; '
      '«Ціна» — не менше 0',
    );
    expect(
      refusal([
        {'field': 'takenDetectedToolId', 'rule': 'required'},
      ]),
      'Перевірте введені дані.',
    );
    expect(refusal(null), 'Перевірте введені дані.');
  });

  test('невідомий код — текст сервера', () {
    expect(S.serverError('no_such_code', 'Текст сервера'), 'Текст сервера');
  });
}
