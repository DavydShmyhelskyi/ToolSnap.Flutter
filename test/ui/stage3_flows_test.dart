import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/ui/core/search_picker.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;
  late FakeGeolocationService geolocation;

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    geolocation: geolocation,
  );

  /// Головна → екран зйомки → одне фото з камери → «Розпізнати».
  Future<void> captureAndRecognize(WidgetTester tester, String action) async {
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer();
    geolocation = FakeGeolocationService();
  });

  testWidgets('взяти: фото → розпізнавання → вибір інструмента → запис', (
    tester,
  ) async {
    await start(tester);
    await captureAndRecognize(tester, S.takeTool);

    // Фото пішло як JPEG, сесія створена з координатами пристрою.
    expect(server.uploads, ['image/jpeg']);
    expect(server.bodies['/photo-sessions'], {
      'latitude': 50.4501,
      'longitude': 30.5234,
      'actionTypeId': 'action-1',
    });

    // Назви від Gemini («Перфоратор», «BOSCH», «GBH 180») зіставлено
    // з довідниками без урахування регістру.
    expect(find.text(S.atLocation('Головний склад')), findsOneWidget);
    expect(find.text('Перфоратор · Bosch GBH 180'), findsOneWidget);
    // Збіглося з довідником: полів немає, доки не скажуть, що це інший інструмент.
    expect(find.byType(SearchPickerField<ToolModel>), findsNothing);
    await tapVisible(tester, find.text(S.confirmOther));
    expect(find.text('Перфоратор'), findsOneWidget);
    expect(find.text('Bosch GBH 180'), findsOneWidget);
    expect(find.text(S.confidence(92)), findsOneWidget);

    // Інструмент при взятті сам не обирається — без нього не пускаємо.
    await tapVisible(tester, find.text(S.confirm));
    expect(find.text(S.chooseToolForEach), findsOneWidget);
    expect(server.actions, isEmpty);

    // Інструмент тепер обирають з пошуком (U4), а не з випадного списку.
    await tapVisible(tester, find.byType(SearchPickerField<Tool>));
    await tester.tap(find.text('S/N: BSH-0099 · 5\u00A0000\u00A0₴').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.confirm));

    expect(server.data('tool.take'), {
      'toolId': spareDrillId,
      'locationId': 'loc-1',
      'dueAt': null,
      'photoSessionId': 'session-1',
      'latitude': 50.4501,
      'longitude': 30.5234,
      'confidence': 0.92,
      'redFlagged': false,
      'manual': false,
      'isMocked': false,
      'lowQuality': false,
    });
    // Фото вже в сесії на сервері — удруге їх не надсилаємо.
    expect(server.files('tool.take'), isEmpty);
    // Після запису — список «Мої інструменти».
    expect(find.text(S.totalLiability), findsOneWidget);
  });

  testWidgets(
    'впізнана кличка підставляє інструмент, а працівник підтверджує',
    (tester) async {
      server.nickname(spareDrillId, 'Жовтий');
      server.detections = [
        {...server.detections.first, 'nickname': 'жовтий'},
      ];
      await start(tester);
      await captureAndRecognize(tester, S.takeTool);

      expect(find.text('Жовтий · S/N: BSH-0099'), findsOneWidget);
      expect(server.actions, isEmpty);
      await tapVisible(tester, find.text(S.confirm));

      expect(server.data('tool.take'), containsPair('toolId', spareDrillId));
    },
  );

  testWidgets('єдиний у компанії інструмент моделі підставляється без клички', (
    tester,
  ) async {
    server.onlyOneDrill();
    await start(tester);
    await captureAndRecognize(tester, S.takeTool);

    expect(find.text('S/N: BSH-0013 · 7\u00A0400\u00A0₴'), findsOneWidget);
    expect(server.actions, isEmpty);
  });

  testWidgets(
    'взяття пошкодженого: критичність, опис і фото до підтвердження',
    (tester) async {
      server.onlyOneDrill();
      server.damageReports.add({
        'id': 'dr-1',
        'toolId': drillId,
        'severity': 'partial',
        'description': 'тріснув патрон',
        'status': 'new',
        'occurredAt': '2026-09-07T10:00:00Z',
        'photoSessionId': 'damage-session',
      });
      await start(tester);
      await captureAndRecognize(tester, S.takeTool);
      await tapVisible(tester, find.text(S.confirm));
      await tester.pumpAndSettle();

      expect(find.text(S.damagedWarningTitle), findsOneWidget);
      expect(find.textContaining('тріснув патрон'), findsOneWidget);
      expect(find.bySemanticsLabel(S.damagePhotoLabel), findsOneWidget);
      expect(find.text(S.continueTaking), findsOneWidget);
      expect(find.text(S.cancel), findsOneWidget);
    },
  );

  testWidgets('повернути: єдиний інструмент на руках обирається сам', (
    tester,
  ) async {
    await start(tester);
    await captureAndRecognize(tester, S.returnTool);

    expect(find.text('S/N: BSH-0013 · 7\u00A0400\u00A0₴'), findsOneWidget);
    // Термін повернення має сенс лише при взятті.
    expect(find.text(S.setDeadline), findsNothing);

    await tapVisible(tester, find.text(S.confirm));

    expect(server.actionTypes, ['tool.return']);
    expect(server.data('tool.return'), containsPair('toolId', drillId));
  });

  testWidgets('далеко від локації: фото не завантажуються', (tester) async {
    server.locationNearby = false;
    await start(tester);
    await captureAndRecognize(tester, S.takeTool);

    expect(find.text(S.noLocationNearby), findsOneWidget);
    expect(server.uploads, isEmpty);
    expect(server.bodies.containsKey('/photo-sessions'), isFalse);
  });

  testWidgets('без дозволу на геолокацію сервер не турбуємо', (tester) async {
    geolocation.reading = const LocationReading.failed(
      LocationFailure.permissionDenied,
    );
    await start(tester);
    await captureAndRecognize(tester, S.takeTool);

    expect(find.text(S.locationDenied), findsOneWidget);
    expect(server.writes, isEmpty);
  });

  testWidgets('нічого не розпізнано: лишаємось на зйомці з фото', (
    tester,
  ) async {
    server.detections = [];
    await start(tester);
    await captureAndRecognize(tester, S.takeTool);

    expect(find.text(S.nothingDetected), findsOneWidget);
    expect(find.byTooltip(S.removePhoto), findsOneWidget);
  });

  testWidgets('камера додає кілька фото; галереї для взяття немає', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    expect(find.text(S.gallery), findsNothing);
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    expect(find.byTooltip(S.removePhoto), findsNWidgets(2));

    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();

    expect(server.uploads, ['image/jpeg', 'image/jpeg']);
  });
}
