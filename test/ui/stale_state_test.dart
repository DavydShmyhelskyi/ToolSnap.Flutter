import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/detection_repository.dart';
import 'package:toolsnap_mobile/data/repositories/rental_repository.dart';
import 'package:toolsnap_mobile/data/repositories/vehicle_repository.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';
import 'package:toolsnap_mobile/ui/home/home_screen.dart';
import 'package:toolsnap_mobile/utils/result.dart';

import '../fakes.dart';

/// Те, що змінюється саме з плином часу, телефон рахує сам, а не бере зі збереженого.
void main() {
  late FakeServer server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    server = FakeServer()..modules = ['work_time', 'tool_rental'];
  });

  Future<T> start<T>(
    WidgetTester tester, {
    String role = 'worker',
    GeolocationService? geolocation,
  }) async {
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': role}),
    });
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      geolocation: geolocation,
    );
    return tester.element(find.byType(HomeScreen)).read<T>();
  }

  testWidgets('техніка стає простроченою без відповіді сервера', (
    tester,
  ) async {
    server.vehicleAssignments.clear();
    server.vehicleAssignments.add({
      'id': 'va-1',
      'vehicleId': 'v-1',
      'userId': meId,
      'takenAt': '2026-01-01T08:00:00Z',
      'returnedAt': null,
      'dueAt': '2026-01-02T08:00:00Z',
      'isOverdue': false,
    });
    final vehicles = await start<VehicleRepository>(tester);

    final result = await vehicles.assignments(meId);

    expect((result as Ok).value.single.isOverdue, isTrue);
  });

  testWidgets('оренда стає простроченою без відповіді сервера', (tester) async {
    server.rentals.add({
      'id': 'rent-1',
      'renterName': 'ТОВ «Будмайстер»',
      'dueAt': '2026-01-02T08:00:00Z',
      'isOverdue': false,
      'items': <Map<String, Object?>>[],
    });
    final rentals = await start<RentalRepository>(tester, role: 'admin');

    final result = await rentals.rentals();

    expect((result as Ok).value.single.isOverdue, isTrue);
  });

  testWidgets('загублений і виданий клієнтові інструменти не вільні', (
    tester,
  ) async {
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
          'handedOverAt': '2026-01-01T08:00:00Z',
          'returnedAt': null,
        },
      ],
    });
    final free = await start<DetectionRepository>(tester, role: 'admin');
    Future<List<String>> ids() async =>
        ((await free.searchAvailable(toolTypeId: 'type-other')) as Ok).value
            .map<String>((tool) => tool.id as String)
            .toList();
    expect(await ids(), ['tool-8']);
  });

  testWidgets('початок зміни — мить натискання, а не кінець пошуку координат', (
    tester,
  ) async {
    await start<DetectionRepository>(tester, geolocation: _SlowGeolocation());
    await openFromDrawer(tester, S.menuWorkTime);
    final tapped = DateTime.now().toUtc();
    await tester.runAsync(() async {
      await tester.tap(find.text(S.shiftStart));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pumpAndSettle();

    expect(server.actionTypes.last, 'shift.start');
    final sent = DateTime.parse(server.actions.last['occurredAt']! as String);
    expect(sent.difference(tapped).inMilliseconds, lessThan(700));
  });
}

class _SlowGeolocation extends FakeGeolocationService {
  @override
  Future<LocationReading> current() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return super.current();
  }
}
