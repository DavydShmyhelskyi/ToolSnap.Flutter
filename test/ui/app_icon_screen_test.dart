import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/services/app_icon_service.dart';

import '../fakes.dart';

/// Екран «Піктограма застосунку» в профілі.
void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
      'tour_seen_$meId': true,
    });
  });

  Future<void> openScreen(WidgetTester tester, FakeAppIconService icons) async {
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      database: LocalDatabase.inMemory(),
      appIcons: icons,
    );
    await openFromDrawer(tester, S.profileTitle);
    await tester.tap(find.text(S.appIconTitle));
    await tester.pumpAndSettle();
  }

  testWidgets('показує всі варіанти й позначає поточний', (tester) async {
    await openScreen(tester, FakeAppIconService(variant: AppIconVariant.dark));

    for (final variant in AppIconVariant.values) {
      expect(find.byKey(ValueKey('app-icon-${variant.name}')), findsOneWidget);
    }
    expect(find.text(S.appIconName('dark')), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.textContaining('із затримкою'), findsWidgets);
  });

  testWidgets('вибір просить підтвердження й змінює піктограму', (
    tester,
  ) async {
    final icons = FakeAppIconService();
    await openScreen(tester, icons);

    await tester.tap(find.byKey(const ValueKey('app-icon-mono')));
    await tester.pumpAndSettle();
    expect(find.text(S.appIconConfirmTitle), findsOneWidget);
    expect(icons.selected, isEmpty);

    await tester.tap(find.text(S.appIconApply));
    await tester.pumpAndSettle();

    expect(icons.selected, [AppIconVariant.mono]);
    expect(find.text(S.appIconChanged), findsOneWidget);
    // Усе локально: сервер про вибір не знає.
    expect(server.writes.where((w) => w.contains('icon')), isEmpty);
  });

  testWidgets('скасування нічого не змінює', (tester) async {
    final icons = FakeAppIconService();
    await openScreen(tester, icons);

    await tester.tap(find.byKey(const ValueKey('app-icon-light')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.cancel));
    await tester.pumpAndSettle();

    expect(icons.selected, isEmpty);
  });

  testWidgets('відмова системи показує помилку', (tester) async {
    await openScreen(tester, FakeAppIconService(fails: true));

    await tester.tap(find.byKey(const ValueKey('app-icon-dark')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.appIconApply));
    await tester.pumpAndSettle();

    expect(find.text(S.appIconFailed), findsOneWidget);
  });

  testWidgets('без підтримки платформи пункту в профілі немає', (tester) async {
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      database: LocalDatabase.inMemory(),
      appIcons: FakeAppIconService(supported: false),
    );
    await openFromDrawer(tester, S.profileTitle);

    expect(find.text(S.appIconTitle), findsNothing);
  });
}
