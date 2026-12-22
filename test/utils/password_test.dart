import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/utils/password.dart';

void main() {
  test('новий пароль: від 8 символів, велика, мала літера й цифра', () {
    expect(isStrongPassword('Aa123456'), isTrue);
    for (final weak in ['Aa12345', 'aa123456', 'AA123456', 'Aabcdefg']) {
      expect(isStrongPassword(weak), isFalse, reason: weak);
    }
  });
}
