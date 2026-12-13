import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/routing/routes.dart';

import '../fakes.dart';

/// Push про «не працює» веде на сповіщення: у списку має бути сама подія.
void main() {
  late FakeServer server;
  late FakeNotificationService notifications;

  Map<String, Object?> report(String id, String severity, {String? vehicle}) =>
      {
        'id': id,
        'toolId': vehicle == null ? drillId : null,
        'vehicleId': vehicle,
        'type': vehicle == null ? 'damage' : 'engine',
        'severity': severity,
        'description': 'опис $id',
        'status': 'new',
        'stage': 'card',
        'occurredAt': '2026-09-07T10:00:00Z',
      };

  Future<void> start(WidgetTester tester, String role) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': role}),
    });
    server = FakeServer();
    server.damageReports.addAll([
      report('dr-broken', 'broken'),
      report('dr-engine', 'broken', vehicle: 'veh-1'),
      report('dr-scratch', 'partial'),
    ]);
    notifications = FakeNotificationService();
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      notifications: notifications,
    );
    notifications.open(Routes.notifications);
    await tester.pumpAndSettle();
  }

  testWidgets('адміністратор бачить репорти «не працює», дрібні — ні', (
    tester,
  ) async {
    await start(tester, 'admin');

    expect(find.text(S.noticeCriticalTool), findsOneWidget);
    expect(find.text(S.noticeCriticalVehicle), findsOneWidget);
    expect(find.textContaining('опис dr-scratch'), findsNothing);
  });

  testWidgets('працівнику чужі репорти не показуються', (tester) async {
    await start(tester, 'worker');

    expect(find.text(S.noticeCriticalTool), findsNothing);
    expect(find.text(S.noticeCriticalVehicle), findsNothing);
  });
}
