import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';

import '../fakes.dart';

/// Модуль «Фотозвіт»: звіт із фото й інструментом, відповідь на уточнення.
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
    server = FakeServer()..modules = ['work_report'];
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    database: LocalDatabase.inMemory(),
  );

  testWidgets('звіт без фото не відправляється, з фото — іде на сервер', (
    tester,
  ) async {
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);
    expect(find.text(S.reportsEmpty), findsOneWidget);

    await tester.tap(find.text(S.reportNew));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Змонтовано 12 м кабелю');
    await tapVisible(tester, find.text(S.reportSend));
    expect(find.text(S.reportNeedPhoto), findsOneWidget);
    expect(server.actions, isEmpty);

    await tapVisible(tester, find.text(S.reportAddGallery));
    // Перфоратор на руках — можна позначити, що працював ним.
    await tapVisible(tester, find.byType(CheckboxListTile).first);
    await tapVisible(tester, find.text(S.reportSend));

    expect(server.actionTypes, ['report.create']);
    expect(server.files('report.create'), [
      'photo image/jpeg',
      'photo image/png',
    ]);
    expect(server.data('report.create')['note'], 'Змонтовано 12 м кабелю');
    expect(server.data('report.create')['toolIds'], isNotEmpty);
    expect(find.text('Змонтовано 12 м кабелю'), findsOneWidget);
    expect(find.text(S.reportSubmitted), findsOneWidget);
  });

  testWidgets('на «потрібні уточнення» працівник відповідає з телефона', (
    tester,
  ) async {
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': '2026-11-14T09:00:00Z',
      'note': 'Щиток зібрано',
      'status': 'needs_info',
      'photos': [
        {'id': 'ph-1', 'position': 0},
      ],
      'toolIds': const <Object?>[],
      'comments': <Map<String, Object?>>[
        {
          'id': 'c-1',
          'authorName': 'Адміністратор',
          'text': 'Додайте фото щитка',
          'createdAt': '2026-11-14T10:00:00Z',
        },
      ],
    });
    await start(tester);
    await openFromDrawer(tester, S.menuWorkReports);

    expect(find.text(S.reportNeedsInfo), findsOneWidget);
    expect(find.text('Додайте фото щитка'), findsOneWidget);

    await tapVisible(tester, find.text(S.reportAnswer));
    await tester.enterText(find.byType(TextField), 'Фото завтра');
    await tester.tap(find.widgetWithText(FilledButton, S.reportAnswer));
    await tester.pumpAndSettle();

    expect(server.actionTypes, ['report.comment']);
    expect(server.data('report.comment'), {
      'reportId': 'wr-9',
      'note': 'Фото завтра',
    });
    expect(find.text('Фото завтра'), findsOneWidget);
  });
}
