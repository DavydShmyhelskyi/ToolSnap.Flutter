import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/routing/routes.dart';
import 'package:toolsnap_mobile/ui/core/theme.dart';

import '../fakes.dart';

/// Текст на кольорових картках і в шапці читається (4,5:1) у світлій і темній темах
/// з кожним кольором, який може вибрати користувач.
void main() {
  for (final dark in [false, true]) {
    for (final header in [null, ...AppTheme.headerColors]) {
      final name =
          '${dark ? 'темна' : 'світла'}, '
          '${header == null ? 'типовий колір' : header.toARGB32().toRadixString(16)}';

      testWidgets('контраст: $name', (tester) async {
        FlutterSecureStorage.setMockInitialValues({
          'access_token': 'access',
          'refresh_token': 'refresh',
        });
        SharedPreferences.setMockInitialValues({
          // Адміністратор: працівникові «Оренда» недоступна.
          'current_user': jsonEncode({...authJson(), 'role': 'admin'}),
          if (header != null) 'header_color': header.toARGB32(),
        });
        tester.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final semantics = tester.ensureSemantics();
        final server = FakeServer()..modules = ['work_time', 'tool_rental'];
        server.liabilities.add(server.liability(id: 'li-1'));
        server.vehicleAssignments.first['isOverdue'] = true;
        server.rentals.add({
          'id': 'rent-1',
          'renterName': 'Клієнт',
          'dueAt': '2026-01-01T00:00:00Z',
          'isOverdue': true,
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
        await pumpApp(
          tester,
          server: server,
          biometrics: FakeBiometricService(),
        );

        for (final route in [
          Routes.myTools,
          Routes.tour,
          Routes.vehicles,
          Routes.rentals,
          Routes.notifications,
          Routes.workTime,
          Routes.profile,
        ]) {
          GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
          await tester.pumpAndSettle();
          final result = await textContrastGuideline.evaluate(tester);
          expect(result.passed, isTrue, reason: '$route\n${result.reason}');
        }
        semantics.dispose();
      });
    }
  }
}
