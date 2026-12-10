import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';

import '../fakes.dart';

/// Модуль «Оренда»: видача клієнту й приймання з фото стану.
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
    server = FakeServer()
      ..modules = ['tool_rental']
      ..rentals.add({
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
  });

  testWidgets(
    'інструмент видають із фото й приймають із позначкою пошкодження',
    (tester) async {
      await pumpApp(
        tester,
        server: server,
        biometrics: FakeBiometricService(),
        database: LocalDatabase.inMemory(),
      );
      await openFromDrawer(tester, S.menuRentals);
      expect(find.text('ТОВ «Будмайстер»'), findsOneWidget);
      expect(find.text(S.rentalWaiting), findsOneWidget);

      await tester.tap(find.text(S.rentalHandover));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.rentalTakePhoto));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, S.rentalHandover));
      await tester.pumpAndSettle();

      expect(server.actionTypes, ['rental.handover']);
      expect(server.files('rental.handover'), ['photo image/jpeg']);
      expect(find.text(S.rentalHanded), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, S.rentalReturn));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.rentalDamaged));
      await tester.pumpAndSettle();
      // Без опису пошкодження не відправляємо.
      await tester.tap(find.widgetWithText(FilledButton, S.rentalReturn).last);
      await tester.pumpAndSettle();
      expect(find.text(S.rentalNeedNote), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Тріснув корпус');
      await tester.tap(find.widgetWithText(FilledButton, S.rentalReturn).last);
      await tester.pumpAndSettle();

      expect(server.actionTypes, ['rental.handover', 'rental.return']);
      expect(server.data('rental.return')['damageNote'], 'Тріснув корпус');
      expect(find.text(S.rentalReturned), findsOneWidget);
    },
  );
}
