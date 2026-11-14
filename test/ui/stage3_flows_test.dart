import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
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

  Map<String, Object?> firstItem(String path) =>
      (server.bodies[path]!['items']! as List<Object?>).single!
          as Map<String, Object?>;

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
    expect(find.text('перфоратор'), findsOneWidget);
    expect(find.text('bosch gbh 180'), findsOneWidget);
    expect(find.text(S.confidence(92)), findsOneWidget);

    // Інструмент при взятті сам не обирається — без нього не пускаємо.
    await tapVisible(tester, find.text(S.confirm));
    expect(find.text(S.chooseToolForEach), findsOneWidget);
    expect(server.bodies.containsKey('/detected-tools/batch'), isFalse);

    await tapVisible(tester, find.byType(DropdownButtonFormField<Tool?>));
    await tester.tap(find.text('S/N: BSH-0099 · 5000.00 грн').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.confirm));

    expect(firstItem('/detected-tools/batch'), {
      'photoSessionId': 'session-1',
      'toolTypeId': 'type-1',
      'brandId': 'brand-1',
      'modelId': 'model-1',
      'serialNumber': 'BSH-0099',
      'confidence': 0.92,
      'redFlagged': false,
    });
    expect(firstItem('/tool-assignments/batch'), {
      'takenDetectedToolId': 'detected-0',
      'toolId': spareDrillId,
      'userId': meId,
      'locationId': 'loc-1',
      'dueAt': null,
    });
    // Після запису — список «Мої інструменти».
    expect(find.text(S.totalLiability), findsOneWidget);
  });

  testWidgets('повернути: єдиний інструмент на руках обирається сам', (
    tester,
  ) async {
    await start(tester);
    await captureAndRecognize(tester, S.returnTool);

    expect(find.text('S/N: BSH-0013 · 7400.00 грн'), findsOneWidget);
    // Термін повернення має сенс лише при взятті.
    expect(find.text(S.setDeadline), findsNothing);

    await tapVisible(tester, find.text(S.confirm));

    expect(firstItem('/tool-assignments/batch/return'), {
      'toolAssignmentId': 'as-1',
      'locationId': 'loc-1',
      'returnedDetectedToolId': 'detected-0',
    });
    expect(server.bodies.containsKey('/tool-assignments/batch'), isFalse);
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

  testWidgets('галерея додає кілька фото; PNG іде як image/png', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.gallery));
    await tester.pumpAndSettle();
    expect(find.byTooltip(S.removePhoto), findsNWidgets(2));

    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();

    expect(server.uploads, ['image/jpeg', 'image/png']);
  });
}
