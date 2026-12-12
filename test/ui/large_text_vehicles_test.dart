import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../fakes.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
  });

  testWidgets('з великим шрифтом вкладки техніки прокручуються', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      server: FakeServer(),
      biometrics: FakeBiometricService(),
    );

    await openFromDrawer(tester, S.menuVehicles);

    expect(tester.widget<TabBar>(find.byType(TabBar)).isScrollable, isTrue);
  });

  testWidgets('шрифт 2,0: основні розділи відкриваються без переповнень', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      server: FakeServer(),
      biometrics: FakeBiometricService(),
    );

    for (final section in [
      S.menuMyTools,
      S.menuVehicles,
      S.menuHistoryDebts,
    ]) {
      await openFromDrawer(tester, section);

      final error = tester.takeException();
      expect(error, isNull, reason: section);
    }
  });
}
