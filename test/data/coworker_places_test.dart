import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/sync/local_store.dart';
import 'package:toolsnap_mobile/data/sync/sections.dart';

import '../fakes.dart';

/// Де зараз колеги, працівник не бачить і на телефоні не зберігає.
void main() {
  Future<LocalDatabase> run(WidgetTester tester, String role) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': role}),
    });
    final database = LocalDatabase.inMemory();
    await pumpApp(
      tester,
      server: FakeServer(),
      biometrics: FakeBiometricService(),
      database: database,
    );
    Map<String, Object?> placed(String id) => {
      'id': id,
      'fullName': id,
      'isActive': true,
      'latitude': 50.1,
      'longitude': 30.2,
    };
    final store = tester
        .element(find.byType(Scaffold).first)
        .read<LocalStore>();
    // Запис із координатами лишився від попередньої версії застосунку...
    database.putRecord(Sections.users, placed('colleague'));
    store.bindTo(meId);
    // ...або їх надіслав старіший сервер.
    store.applyChanges({
      'cursor': 7,
      'changed': {
        Sections.users: [placed('synced'), placed(meId)],
      },
    });
    return database;
  }

  Map<String, Object?> user(LocalDatabase db, String id) =>
      db.records(Sections.users).singleWhere((u) => u['id'] == id);

  testWidgets('працівник: координати колег стираються, власні лишаються', (
    tester,
  ) async {
    final database = await run(tester, 'worker');
    expect(user(database, 'colleague').containsKey('latitude'), isFalse);
    expect(user(database, 'colleague').containsKey('longitude'), isFalse);
    expect(user(database, 'synced').containsKey('latitude'), isFalse);
    expect(user(database, meId)['latitude'], 50.1);
  });

  testWidgets('адміністратор: координати колег на місці', (tester) async {
    final database = await run(tester, 'admin');
    expect(user(database, 'colleague')['latitude'], 50.1);
  });
}
