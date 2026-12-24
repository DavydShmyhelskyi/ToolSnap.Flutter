import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';

import 'package:toolsnap_mobile/data/sync/sync_service.dart';

import '../fakes.dart';

/// QR-наліпка: інструмент без розпізнавання, лише фото й підтвердження.
void main() {
  late FakeServer server;
  late FakePhotoPickerService photos;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer()..modules = ['tool_qr'];
    photos = FakePhotoPickerService();
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    photos: photos,
  );

  Future<void> scan(WidgetTester tester, String raw) async {
    photos.qr = raw;
    await tapVisible(tester, find.text(S.qrScan));
  }

  String label(String id) => 'TOOLSNAP:TOOL:${id.toUpperCase()}';

  Future<void> lockAndUnlock(WidgetTester tester) async {
    tester.element(find.byType(Scaffold).first).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    for (final digit in testPin.split('')) {
      await tester.tap(find.byKey(ValueKey('pin-$digit')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'вільний: фото, підтвердження, видача без ШІ; блокування PIN нічого не губить',
    (tester) async {
      await start(tester);
      await scan(tester, label(spareDrillId));

      expect(find.textContaining('BSH-0099'), findsOneWidget);
      expect(find.text(S.recognize), findsNothing);
      expect(find.text(S.chooseManually), findsNothing);

      await tapVisible(tester, find.text(S.camera));
      await lockAndUnlock(tester);
      expect(find.textContaining('BSH-0099'), findsOneWidget);

      await tapVisible(tester, find.text(S.qrNext));
      expect(find.text(S.qrFound), findsOneWidget);
      expect(find.text(S.confidence(100)), findsNothing);

      await lockAndUnlock(tester);
      expect(find.text(S.qrFound), findsOneWidget);

      await tapVisible(tester, find.text(S.confirm));
      final action = server.data('tool.take');
      expect(action['toolId'], spareDrillId);
      // Вибір точний: це не «обрано вручну», за яким адміністратор мав би стежити.
      expect(action['manual'], isFalse);
      expect(server.uploads, isEmpty);
      expect(server.bodies.containsKey('/photo-sessions'), isFalse);
      expect(server.files('tool.take'), hasLength(1));

      // Далі звичайна видача починається з чистого екрана.
      await openFromDrawer(tester, S.menuHome);
      await tapVisible(tester, find.text(S.takeTool));
      expect(find.byIcon(Icons.qr_code_2), findsNothing);
      expect(find.text(S.recognize), findsOneWidget);
    },
  );

  testWidgets('без QR немає кнопок сканування', (tester) async {
    server.modules = [];
    await start(tester);
    expect(find.text(S.takeTool), findsOneWidget);
    expect(find.text(S.qrScan), findsNothing);

    await tapVisible(tester, find.text(S.whereTitle));
    expect(find.byTooltip(S.qrScan), findsNothing);

    // Узяти з картки можна й без наліпки, і це не називається QR.
    await tester.enterText(find.byType(TextField), 'BSH-0099');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.textContaining('BSH-0099').last);
    await tapVisible(tester, find.text(S.takeTool));
    expect(find.byIcon(Icons.qr_code_2), findsNothing);
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.qrNext));
    expect(find.text(S.chosenFromCard), findsOneWidget);
    await tapVisible(tester, find.text(S.confirm));
    expect(server.data('tool.take').containsKey('viaQr'), isFalse);
  });

  testWidgets('QR вимкнули, поки дія чекала мережі: вона відправляється', (
    tester,
  ) async {
    await start(tester);
    server.offline = true;
    await scan(tester, label(spareDrillId));
    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.qrNext));
    await tapVisible(tester, find.text(S.confirm));
    expect(server.actionTypes, isEmpty);

    server
      ..modules = []
      ..offline = false;
    await tester
        .element(find.byType(Scaffold).first)
        .read<SyncService>()
        .sync();
    await tester.pumpAndSettle();
    // Чи вважати її QR, вирішує сервер: сама видача не губиться.
    expect(server.data('tool.take')['viaQr'], isTrue);
  });

  testWidgets('свій: одразу повернення', (tester) async {
    await start(tester);
    await scan(tester, label(drillId));
    expect(find.text(S.returnTitle), findsOneWidget);

    await tapVisible(tester, find.text(S.camera));
    await tapVisible(tester, find.text(S.qrNext));
    await tapVisible(tester, find.text(S.confirm));
    expect(server.data('tool.return')['toolId'], drillId);
  });

  testWidgets('у колеги: картка з тим, хто тримає, без кнопки «взяти»', (
    tester,
  ) async {
    server.toolPlaces[spareDrillId] = {'holderId': ivanId};
    await start(tester);
    await scan(tester, label(spareDrillId));

    expect(find.text(S.toolDetails), findsOneWidget);
    expect(find.text('Іван Петренко'), findsOneWidget);
    expect(find.text(S.takeTool), findsNothing);
  });

  testWidgets('колега взяв щойно: сканер бачить це без ручного оновлення', (
    tester,
  ) async {
    await start(tester);
    server.toolPlaces[spareDrillId] = {'holderId': ivanId};
    await scan(tester, label(spareDrillId));

    expect(find.text(S.toolDetails), findsOneWidget);
    expect(find.text('Іван Петренко'), findsOneWidget);
  });

  testWidgets('чужий код і невідомий інструмент пояснюємо', (tester) async {
    await start(tester);
    await scan(tester, 'https://example.com');
    expect(find.text(S.qrForeign), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await scan(tester, label('cccccccc-cccc-cccc-cccc-cccccccccccc'));
    expect(find.text(S.whereUnknown), findsOneWidget);
  });
}
