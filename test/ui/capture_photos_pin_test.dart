import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';

import '../fakes.dart';

/// Фото зйомки переживають блокування PIN.
void main() {
  late FakeServer server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer()..detectionQueue = true;
  });

  Finder photo() => find.byTooltip(S.removePhoto);

  Future<void> takePhoto(WidgetTester tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
  }

  Future<void> lockAndUnlock(WidgetTester tester) async {
    tester.element(find.byType(Scaffold).first).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    expect(photo(), findsNothing);
    // Не enterPin: під час очікування результату анімується індикатор, і
    // pumpAndSettle не завершився б.
    for (final digit in testPin.split('')) {
      await tester.tap(find.byKey(ValueKey('pin-$digit')));
      await tester.pump();
    }
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('фото на місці після PIN', (tester) async {
    await takePhoto(tester);
    expect(photo(), findsOneWidget);

    await lockAndUnlock(tester);

    expect(photo(), findsOneWidget);
  });

  testWidgets('«Скасувати» після PIN не губить фото', (tester) async {
    server.jobStatuses = ['processing'];
    await takePhoto(tester);
    await tester.tap(find.text(S.recognize));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await lockAndUnlock(tester);
    await tester.tap(find.text(S.cancelDetection));
    await tester.pumpAndSettle();

    expect(photo(), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, S.recognize))
          .enabled,
      isTrue,
    );

    // І ще раз через PIN: уже без завдання на сервері.
    await lockAndUnlock(tester);
    expect(photo(), findsOneWidget);
    // Перерване опитування завершується саме (його таймер).
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('вийшли з екрана самі — фото не повертаються', (tester) async {
    await takePhoto(tester);

    GoRouter.of(tester.element(find.byType(Scaffold).first)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();

    expect(photo(), findsNothing);
  });
}
