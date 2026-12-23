import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../fakes.dart';

void main() {
  testWidgets('кнопки карти стоять біля правого краю', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    await pumpApp(
      tester,
      server: FakeServer(),
      biometrics: FakeBiometricService(),
    );
    await openFromDrawer(tester, S.menuMap);
    final button = tester.getRect(
      find.widgetWithIcon(FloatingActionButton, Icons.my_location),
    );
    final screen = tester.getSize(find.byType(MaterialApp));
    expect(screen.width - button.right, lessThan(24));
  });
}
