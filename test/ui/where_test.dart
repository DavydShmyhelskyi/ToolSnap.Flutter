import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/utils/json.dart';

import '../fakes.dart';

/// «Де інструмент»: хто тримає, на якому об'єкті, коли звільниться.
void main() {
  late FakeServer server;
  late LocalDatabase database;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer();
    database = LocalDatabase.inMemory();
  });

  Future<void> open(WidgetTester tester) async {
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      database: database,
    );
    await tapVisible(tester, find.text(S.whereTitle));
  }

  testWidgets('чужий інструмент: людина, об\'єкт і термін; працює без мережі', (
    tester,
  ) async {
    final due = DateTime.now().toUtc().add(const Duration(days: 2));
    server.toolPlaces[spareDrillId] = {
      'holderId': ivanId,
      'takenLocationId': 'loc-1',
      'dueAt': due.toIso8601String(),
    };
    await open(tester);
    server.offline = true;

    await tester.enterText(find.byType(TextField), 'петренко');
    await tester.pumpAndSettle();

    expect(find.text('Іван Петренко · Головний склад'), findsOneWidget);
    expect(find.text(S.whereFreeOn(formatDateTime(due))), findsOneWidget);

    await tester.tap(find.text('Іван Петренко · Головний склад'));
    await tester.pumpAndSettle();
    expect(find.text('BSH-0099'), findsOneWidget);
    expect(find.text('Іван Петренко · Головний склад'), findsOneWidget);
  });

  testWidgets('позначка важливіша за видачу; прострочене видно', (
    tester,
  ) async {
    server.toolPlaces[spareDrillId] = {'holderId': ivanId, 'mark': 'lost'};
    await open(tester);

    await tester.enterText(find.byType(TextField), 'BSH-0099');
    await tester.pumpAndSettle();
    expect(find.text(S.whereLost), findsOneWidget);
    expect(find.textContaining('Іван Петренко'), findsNothing);

    await tester.enterText(find.byType(TextField), 'такого немає');
    await tester.pumpAndSettle();
    expect(find.text(S.whereNothing), findsOneWidget);
  });

  testWidgets('після оновлення застосунок один раз забирає все заново', (
    tester,
  ) async {
    await open(tester);
    expect(database.meta(LocalStore.cursorKey), isNotNull);
    expect(database.meta('format'), '4');

    Future<void> refresh() async {
      server.syncCursors.clear();
      await tester.fling(
        find.byType(ListView).last,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
    }

    await refresh();
    expect(server.syncCursors.first, isNotNull);

    // База від попередньої версії: позначка є, набору полів ще немає.
    database.setMeta('format', '3');
    await refresh();
    expect(server.syncCursors.first, isNull);
    expect(database.meta('format'), '4');
  });
}
