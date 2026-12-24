import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/utils/sorting.dart';

void main() {
  test('імена стоять за українською абеткою', () {
    final names = [
      'Ярослав',
      'Ігор',
      'Євген',
      'Їжак',
      'Іван',
      'Ґалаґан',
      'Андрій',
      'Гриць',
      'Дмитро',
      'Елла',
      'Ждан',
      'Ирина',
      'Йосип',
    ];
    expect(names..sort(compareNames), [
      'Андрій',
      'Гриць',
      'Ґалаґан',
      'Дмитро',
      'Елла',
      'Євген',
      'Ждан',
      'Ирина',
      'Іван',
      'Ігор',
      'Їжак',
      'Йосип',
      'Ярослав',
    ]);
  });
}
