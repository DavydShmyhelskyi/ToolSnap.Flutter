import 'package:flutter_test/flutter_test.dart';

import 'api_contract.dart';

void main() {
  test('правильна, неповна й порожня відповідь проходять', () {
    expect(
      contractErrors('GET', '/tools', [
        {'id': '1', 'price': 10, 'nickname': null},
      ]),
      isEmpty,
    );
    expect(contractErrors('GET', '/tools', const <Object?>[]), isEmpty);
    // Точний маршрут важливіший за маршрут із параметром.
    expect(
      contractErrors('GET', '/fuel-logs/pending', const <Object?>[]),
      isEmpty,
    );
  });

  test('помічає зайве поле, не той тип, null і чужий маршрут', () {
    List<String> tool(Map<String, Object?> json) =>
        contractErrors('GET', '/tools', [json]);
    expect(tool({'colour': 'red'}), [
      'GET /tools[0].colour: такого поля в ToolDto немає',
    ]);
    expect(tool({'price': '10'}), [
      'GET /tools[0].price: String, а сервер дає number',
    ]);
    expect(tool({'price': null}), [
      'GET /tools[0].price: null, а сервер завжди дає number',
    ]);
    expect(contractErrors('GET', '/no-such-route', null), [
      'GET /no-such-route: такого маршруту на сервері немає',
    ]);
  });
}
