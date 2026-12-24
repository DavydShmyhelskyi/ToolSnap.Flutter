import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';
import 'package:toolsnap_mobile/ui/confirm/confirm_screen.dart';
import 'package:toolsnap_mobile/utils/geo.dart';

import 'package:toolsnap_mobile/ui/core/widgets.dart';

import '../fakes.dart';

/// В1 (перша частина): далеко від локації — відстань, точність GPS і «Оновити геопозицію».
void main() {
  late FakeServer server;
  late FakeGeolocationService geolocation;

  // «Головний склад» у фейковому сервері.
  const store = (latitude: 50.4501, longitude: 30.5234);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    server = FakeServer();
    geolocation = FakeGeolocationService()
      ..reading = const LocationReading.ok(50.4550, 30.5234, accuracy: 25);
  });

  Future<void> recognizeFarAway(WidgetTester tester) async {
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      geolocation: geolocation,
    );
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();
  }

  // Об'єкт «Лівий берег» — друга активна локація.
  const leftBank = (latitude: 50.4530, longitude: 30.5270);

  int metersTo(double latitude, double longitude, [GeoPoint to = store]) =>
      distanceMeters((latitude: latitude, longitude: longitude), to).round();

  testWidgets('далеко від локації: видно відстань до найближчої й точність GPS', (
    tester,
  ) async {
    await recognizeFarAway(tester);

    expect(find.text(S.noLocationNearby), findsOneWidget);
    expect(
      find.text(
        // З цієї точки ближчий об'єкт «Лівий берег», а не склад.
        '${S.nearestLocationDistance('Об\'єкт «Лівий берег»', metersTo(50.4550, 30.5234, leftBank))} '
        '${S.gpsAccuracy(25)}',
      ),
      findsOneWidget,
    );
    expect(find.text(S.refreshLocation), findsOneWidget);
    // Обходу немає: на підтвердження без локації не потрапили.
    expect(find.byType(ConfirmScreen), findsNothing);
  });

  testWidgets(
    'дозволено лише приблизне місце: пояснюємо й ведемо в налаштування',
    (tester) async {
      var opened = 0;
      final original = OpenSettingsButton.open;
      OpenSettingsButton.open = () async => ++opened > 0;
      addTearDown(() => OpenSettingsButton.open = original);
      geolocation.reading = const LocationReading.failed(
        LocationFailure.approximate,
      );

      await recognizeFarAway(tester);

      expect(find.text(S.locationApproximate), findsOneWidget);
      expect(find.text(S.locationUnavailable), findsNothing);
      await tester.ensureVisible(find.text(S.openAppSettings));
      await tester.tap(find.text(S.openAppSettings));
      expect(opened, 1);
    },
  );

  testWidgets('збій геолокації налаштуваннями не виправити: кнопки немає', (
    tester,
  ) async {
    geolocation.reading = const LocationReading.failed(
      LocationFailure.unavailable,
    );

    await recognizeFarAway(tester);

    expect(find.text(S.locationUnavailable), findsOneWidget);
    expect(find.text(S.openAppSettings), findsNothing);
  });

  testWidgets(
    '«Оновити геопозицію» перераховує: ближче, але ще далеко — нові цифри',
    (tester) async {
      await recognizeFarAway(tester);

      geolocation.reading = const LocationReading.ok(50.4520, 30.5234);
      await tester.tap(find.text(S.refreshLocation));
      await tester.pumpAndSettle();

      expect(
        find.text(
          '${S.nearestLocationDistance('Головний склад', metersTo(50.4520, 30.5234))} '
          '${S.gpsAccuracyUnknown}',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('±25 м'), findsNothing);
    },
  );

  testWidgets(
    '«Оновити геопозицію» поруч зі складом — помилка зникає, можна продовжувати',
    (tester) async {
      await recognizeFarAway(tester);

      geolocation.reading = const LocationReading.ok(
        50.4501,
        30.5234,
        accuracy: 8,
      );
      await tester.tap(find.text(S.refreshLocation));
      await tester.pumpAndSettle();

      expect(find.text(S.noLocationNearby), findsNothing);
      expect(find.text(S.refreshLocation), findsNothing);
      expect(
        find.text(S.locationFoundNearby('Головний склад')),
        findsOneWidget,
      );

      await tester.tap(find.text(S.recognize));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmScreen), findsOneWidget);
    },
  );
}
