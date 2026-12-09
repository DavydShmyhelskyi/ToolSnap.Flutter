// Вибір піктограми на справжньому пристрої: профіль → «Піктограма застосунку» →
// варіант → підтвердження. Перемикання йде через справжній канал і PackageManager.
//
// Запуск (варіант: main, dark, light, mono):
//   flutter test integration_test/app_icon_test.dart -d <пристрій> --dart-define=ICON=dark

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/app_icon_service.dart';

import '../test/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const wanted = String.fromEnvironment('ICON', defaultValue: 'dark');

  testWidgets('вибір піктограми змінює alias у системі', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
      'tour_seen_$meId': true,
    });
    final service = AndroidAppIconService();
    final variant = AppIconVariant.fromName(wanted);

    await pumpApp(
      tester,
      server: FakeServer(),
      biometrics: FakeBiometricService(),
      phoneSurface: false,
      appIcons: service,
    );
    await openFromDrawer(tester, S.profileTitle);
    await tester.tap(find.text(S.appIconTitle));
    await tester.pumpAndSettle();

    if (await service.current() != variant) {
      await tester.tap(find.byKey(ValueKey('app-icon-${variant.name}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.appIconApply));
      await tester.pumpAndSettle();
      expect(find.text(S.appIconChanged), findsOneWidget);
    }

    expect(await service.current(), variant);
  });
}
