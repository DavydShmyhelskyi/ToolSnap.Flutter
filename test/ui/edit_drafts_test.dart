import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/work_edit_repository.dart';

import '../fakes.dart';

void main() {
  final draft = EditDraft(
    id: 'd1',
    kind: EditDraft.shiftAdd,
    title: 'Зміна 10.12',
    deadline: DateTime.utc(2026, 12, 17),
    data: {'reason': 'забув'},
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
      'edit_drafts_$meId': [jsonEncode(draft.toJson())],
    });
  });

  testWidgets(
    'мережа з\'явилась: сповіщення про чернетки, нічого не надіслано',
    (tester) async {
      final connectivity = FakeConnectivity();
      final notifications = FakeNotificationService();
      final server = FakeServer();
      await pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        connectivity: connectivity,
        notifications: notifications,
      );

      connectivity.restore();
      await tester.pumpAndSettle();

      expect(
        notifications.shown.where((n) => n.startsWith(S.confirmEdits)),
        hasLength(1),
      );
      expect(server.writes.where((r) => r.contains('work-shifts')), isEmpty);
    },
  );
}
