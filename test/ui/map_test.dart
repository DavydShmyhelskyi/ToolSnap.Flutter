import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/services/device_services.dart';
import 'package:toolsnap_mobile/data/services/geocoding_service.dart';
import 'package:toolsnap_mobile/ui/map/map_screen.dart';
import 'package:toolsnap_mobile/ui/map/map_view_model.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;
  late FakeGeolocationService geolocation;

  /// Запити пошуку адрес і відповідь на них.
  final addressQueries = <Uri>[];
  var addressResponse = http.Response('[]', 200);

  /// Запускає застосунок із сесією Олени й відкриває карту.
  Future<void> openMap(WidgetTester tester) async {
    await pumpApp(
      tester,
      server: server,
      biometrics: FakeBiometricService(),
      geolocation: geolocation,
      geocoding: GeocodingService(
        client: MockClient((request) async {
          addressQueries.add(request.url);
          return addressResponse;
        }),
      ),
    );
    await openFromDrawer(tester, S.menuMap);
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
    // Користувач стоїть на «Головному складі».
    geolocation = FakeGeolocationService();
    addressQueries.clear();
    addressResponse = http.Response('[]', 200);
  });

  test('відстань: гаверсинус і зрозумілий формат', () {
    const kyiv = (latitude: 50.4501, longitude: 30.5234);
    const lviv = (latitude: 49.8397, longitude: 24.0297);

    expect(MapViewModel.distanceMeters(kyiv, kyiv), 0);
    // Київ — Львів по прямій ≈ 468 км.
    expect(MapViewModel.distanceMeters(kyiv, lviv) / 1000, closeTo(468, 5));
    expect(formatDistance(42.4), '42 м');
    expect(formatDistance(3449), '3.4 км');
  });

  testWidgets('показує лише активні локації та власне місце', (tester) async {
    await openMap(tester);

    expect(find.byKey(const ValueKey('location-loc-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('location-loc-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('location-loc-3')), findsNothing);
    expect(find.byTooltip(S.mapMyPosition), findsWidgets);
  });

  testWidgets('список — від найближчої; вибір відкриває картку з відстанню', (
    tester,
  ) async {
    await openMap(tester);
    await tester.tap(find.byTooltip(S.mapList));
    await tester.pumpAndSettle();

    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect((tiles[0].title! as Text).data, 'Головний склад');
    expect((tiles[0].trailing! as Text).data, '0 м');
    expect((tiles[1].title! as Text).data, 'Об\'єкт «Лівий берег»');
    expect(find.text('Закритий склад'), findsNothing);

    await tester.tap(find.text('Головний склад'));
    await tester.pumpAndSettle();

    // У радіусі 50 м сервер дозволяє брати й повертати інструмент.
    expect(find.textContaining(S.mapDistance('0 м')), findsOneWidget);
    expect(find.textContaining(S.mapWithinRange), findsOneWidget);
    // Два інструменти лежать на складі; той, що на руках, не рахується.
    expect(find.textContaining(S.mapToolsHere(2)), findsOneWidget);
    expect(find.textContaining('вул. Складська, 1'), findsOneWidget);
  });

  testWidgets('пошук фільтрує локації; порожній результат пояснюється', (
    tester,
  ) async {
    await openMap(tester);

    await tester.enterText(find.byType(TextField), 'лівий');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('location-loc-1')), findsNothing);
    expect(find.byKey(const ValueKey('location-loc-2')), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'немає такої');
    await tester.pumpAndSettle();
    // Це ще не пошук адреси — підказуємо, як його запустити.
    expect(find.text(S.mapNoLocationMatch), findsOneWidget);

    await tester.tap(find.byTooltip(S.mapClearSearch));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('location-loc-1')), findsOneWidget);
  });

  testWidgets('адреса: пошук лише за дією, вибір ставить позначку', (
    tester,
  ) async {
    addressResponse = http.Response.bytes(
      utf8.encode(
        jsonEncode([
          {
            'display_name': 'Хрещатик, 22, Київ',
            'lat': '50.4505',
            'lon': '30.5238',
          },
        ]),
      ),
      200,
    );
    await openMap(tester);

    await tester.enterText(find.byType(TextField), 'Хрещатик 22');
    await tester.pumpAndSettle();
    expect(addressQueries, isEmpty);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(addressQueries.single.queryParameters['q'], 'Хрещатик 22');

    await tester.tap(find.text('Хрещатик, 22, Київ'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.place), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Хрещатик, 22, Київ'), findsOneWidget);
    // Фільтр скинуто: локації компанії знову на карті.
    expect(find.byKey(const ValueKey('location-loc-1')), findsOneWidget);

    await tester.tap(find.byTooltip(S.mapCloseCard));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.place), findsNothing);
  });

  testWidgets('адреса: нічого не знайдено та помилка сервісу', (tester) async {
    await openMap(tester);

    await tester.enterText(find.byType(TextField), 'немає такої');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(S.mapSearchAddress));
    await tester.pumpAndSettle();
    expect(find.text(S.mapAddressNotFound), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(TextField)))
        .removeCurrentSnackBar();
    addressResponse = http.Response('', 429);
    await tester.tap(find.byTooltip(S.mapSearchAddress));
    await tester.pumpAndSettle();
    expect(find.text(S.mapAddressFailed), findsOneWidget);
  });

  testWidgets('без дозволу на геолокацію карта працює, але без відстаней', (
    tester,
  ) async {
    geolocation.reading = const LocationReading.failed(
      LocationFailure.permissionDenied,
    );
    await openMap(tester);

    expect(find.text(S.locationDenied), findsOneWidget);
    expect(find.byKey(const ValueKey('location-loc-1')), findsOneWidget);

    await tester.tap(find.byTooltip(S.mapList));
    await tester.pumpAndSettle();
    final first = tester.widgetList<ListTile>(find.byType(ListTile)).first;
    expect(first.trailing, isNull);
  });

  testWidgets('порожній стан: у компанії немає локацій', (tester) async {
    server.locations = [];
    await openMap(tester);

    expect(find.text(S.mapNoLocations), findsOneWidget);
  });

  testWidgets('помилка сервера: повідомлення і повтор', (tester) async {
    final saved = server.locations;
    server.failLocations = true;
    await openMap(tester);
    expect(find.text(S.requestFailed), findsOneWidget);

    server
      ..failLocations = false
      ..locations = saved;
    await tester.tap(find.text(S.retry));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('location-loc-1')), findsOneWidget);
  });

  testWidgets('широкий екран: список стоїть поруч із картою', (tester) async {
    await openMap(tester);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpAndSettle();

    // Окрема кнопка списку не потрібна — він уже на екрані.
    expect(find.byTooltip(S.mapList), findsNothing);
    expect(find.widgetWithText(ListTile, 'Головний склад'), findsOneWidget);
    expect(find.byKey(const ValueKey('location-loc-1')), findsOneWidget);
  });
}
