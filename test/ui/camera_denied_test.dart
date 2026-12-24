import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';

import '../fakes.dart';

/// Камера недоступна (немає дозволу): кожен екран каже про це, а не мовчить.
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
    server = FakeServer()..modules = ['work_report', 'tool_rental'];
    photos = FakePhotoPickerService()..denied = true;
  });

  Future<void> start(WidgetTester tester, String menu) async {
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      database: LocalDatabase.inMemory(),
      photos: photos,
    );
    await openFromDrawer(tester, menu);
  }

  testWidgets('оренда', (tester) async {
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': 'admin'}),
    });
    server.rentals.add({
      'id': 'rent-1',
      'renterName': 'ТОВ «Будмайстер»',
      'dueAt': '2030-01-01T00:00:00Z',
      'isOverdue': false,
      'items': <Map<String, Object?>>[
        {
          'id': 'ri-1',
          'toolId': 'tool-9',
          'serialNumber': 'DWT-1',
          'toolTitle': 'Перфоратор',
          'handedOverAt': null,
          'returnedAt': null,
        },
      ],
    });
    await start(tester, S.menuRentals);
    await tapVisible(tester, find.text(S.rentalHandover));
    await tapVisible(tester, find.text(S.rentalTakePhoto));
    expect(find.text(S.qrDenied), findsOneWidget);

    // Дозвіл дали — помилка зникає.
    photos.denied = false;
    await tapVisible(tester, find.text(S.rentalTakePhoto));
    expect(find.text(S.qrDenied), findsNothing);
    expect(find.text(S.rentalRetakePhoto), findsOneWidget);
  });

  testWidgets('новий фотозвіт: камера й галерея', (tester) async {
    await start(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.reportNew));
    await tapVisible(tester, find.text(S.reportAddCamera));
    expect(find.text(S.qrDenied), findsOneWidget);
    await tapVisible(tester, find.text(S.reportAddGallery));
    expect(find.text(S.qrDenied), findsOneWidget);
  });

  testWidgets('правка фотозвіту', (tester) async {
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
      'note': 'Щиток зібрано',
      'status': 'needs_info',
      'photos': const <Object?>[],
      'toolIds': const <Object?>[],
      'comments': const <Map<String, Object?>>[],
    });
    await start(tester, S.menuWorkReports);
    await tapVisible(tester, find.text(S.editReport));
    await tapVisible(tester, find.text('${S.addPhotoLabel} (0)'));
    expect(find.text(S.qrDenied), findsOneWidget);
  });

  testWidgets('рахунок за ремонт', (tester) async {
    server.damageReports.add({
      'id': 'dr-1',
      'severity': 'partial',
      'description': 'тріснув корпус',
      'status': 'new',
      'occurredAt': '2026-11-14T09:00:00Z',
      'reportedByUserId': meId,
      'hasInvoice': false,
    });
    await start(tester, S.menuLiability);
    await tapVisible(tester, find.byTooltip(S.addInvoice));
    expect(find.text(S.qrDenied), findsOneWidget);
  });
}
