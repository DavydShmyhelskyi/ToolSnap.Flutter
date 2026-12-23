import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show FontLoader, ByteData;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/language_repository.dart';
import 'package:toolsnap_mobile/routing/routes.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;
  setUpAll(() async {
    for (final f in Directory(
      'assets/fonts',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
      await (FontLoader('Manrope')
            ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync()))))
          .load();
    }
  });

  setUp(() {
    S.use('uk');
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode({...authJson(), 'role': 'owner'}),
    });
    final now = DateTime.now().toUtc();
    server = FakeServer()
      ..modules = ['work_time', 'work_report', 'tool_rental'];
    server.liabilities.add(server.liability(id: 'li-1', note: 'Удар об бетон'));
    server.transfers
      ..add(server.transfer(id: 'tr-1', from: ivanId, to: meId))
      ..add(server.transfer(id: 'tr-2', from: meId, to: ivanId));
    server.workReports.add({
      'id': 'wr-9',
      'locationId': 'loc-1',
      'occurredAt': now.toIso8601String(),
      'note': 'Щиток зібрано',
      'status': 'needs_info',
      'photos': const <Object?>[],
      'toolIds': const <Object?>[],
      'comments': const <Map<String, Object?>>[],
    });
    server.damageReports.add({
      'id': 'dr-1',
      'toolId': drillId,
      'severity': 'partial',
      'description': 'тріснув корпус',
      'status': 'new',
      'occurredAt': '2026-11-14T09:00:00Z',
      'reportedByUserId': meId,
      'hasInvoice': false,
    });
    server.workShifts.add({
      'id': 'ws-1',
      'userId': meId,
      'locationId': 'loc-1',
      'startedAt': now.subtract(const Duration(hours: 30)).toIso8601String(),
      'endedAt': now.subtract(const Duration(hours: 22)).toIso8601String(),
      'breaks': <Object?>[],
    });
    server.rentals.add({
      'id': 'rent-1',
      'renterName': 'ТОВ «Будмайстер»',
      'dueAt': '2026-01-01T00:00:00Z',
      'isOverdue': true,
      'items': <Map<String, Object?>>[
        {
          'id': 'ri-1',
          'toolId': 'tool-9',
          'serialNumber': 'DWT-1',
          'toolTitle': 'Перфоратор',
          'handedOverAt': '2026-01-01T00:00:00Z',
          'returnedAt': null,
        },
        {
          'id': 'ri-2',
          'toolId': 'tool-8',
          'serialNumber': 'DWT-2',
          'toolTitle': 'Перфоратор',
          'handedOverAt': null,
          'returnedAt': null,
        },
      ],
    });
  });

  tearDown(() => S.use('uk'));

  Future<void> begin(
    WidgetTester tester,
    Size size,
    double scale,
    String lang,
  ) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    tester
        .element(find.byType(Scaffold).first)
        .read<LanguageRepository>()
        .choose(lang);
    await tester.pumpAndSettle();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
  }

  final found = <String>[];
  void check(WidgetTester tester, String where) {
    Object? e;
    while ((e = tester.takeException()) != null) {
      found.add('$where: ${e.toString().split('\n').first}');
    }
  }

  for (final size in const [Size(320, 568), Size(740, 360)]) {
    for (final scale in const [1.0, 1.5, 2.0]) {
      for (final lang in const ['uk', 'en']) {
        testWidgets('екрани вміщаються: $size $scale $lang', (tester) async {
          found.clear();
          final tag = '${size.width.toInt()} x$scale $lang';
          await begin(tester, size, scale, lang);
          check(tester, '$tag start');
          for (final route in [
            Routes.home,
            Routes.profile,
            Routes.myTools,
            Routes.where,
            '/where/$drillId',
            Routes.transfers,
            Routes.history,
            Routes.map,
            Routes.queue,
            Routes.subscription,
            Routes.adminLogin,
            Routes.appIcon,
            Routes.tour,
            Routes.liability,
            Routes.workTime,
            Routes.workReports,
            Routes.workReportNew,
            Routes.rentals,
            Routes.notifications,
            Routes.vehicles,
            Routes.vehicleSearch,
            Routes.take,
            Routes.pinSetup,
          ]) {
            GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
            await tester.pumpAndSettle();
            check(tester, '$tag $route');
            for (var i = 0; i < 6; i++) {
              final list = find.byType(ListView);
              if (list.evaluate().isEmpty) break;
              await tester.drag(
                list.first,
                const Offset(0, -250),
                warnIfMissed: false,
              );
              await tester.pumpAndSettle();
              check(tester, '$tag $route scrolled');
            }
          }
          expect(found.toSet().join('\n'), '');
        });
        testWidgets('вікно оренди гортається: $size $scale $lang', (
          tester,
        ) async {
          found.clear();
          final tag = '${size.width.toInt()} x$scale $lang';
          await begin(tester, size, scale, lang);
          GoRouter.of(tester.element(find.byType(Scaffold).first))
              .go(Routes.rentals);
          await tester.pumpAndSettle();
          await tapVisible(
            tester,
            find.widgetWithText(FilledButton, S.rentalReturn),
          );
          check(tester, '$tag open');
          await tester.tap(find.text(S.rentalTakePhoto), warnIfMissed: false);
          await tester.pumpAndSettle();
          check(tester, '$tag photo');
          await tester.tap(find.text(S.rentalDamaged), warnIfMissed: false);
          await tester.pumpAndSettle();
          check(tester, '$tag damaged');
          tester.view.viewInsets = FakeViewPadding(bottom: size.height * 0.45);
          await tester.pumpAndSettle();
          check(tester, '$tag keyboard');
          expect(found.toSet().join('\n'), '');
        });
      }
    }
  }

  testWidgets('обмежений доступ: «Мої інструменти» не пропонують узяти', (
    tester,
  ) async {
    server.held.clear();
    server.assignments.clear();
    server.subscriptionState = 'restricted';
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    final home = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text(S.takeTool),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(home.onPressed, isNull);
    await openFromDrawer(tester, S.menuMyTools);
    expect(find.text(S.noTools), findsOneWidget);
    final b = find.widgetWithText(OutlinedButton, S.takeTool);
    expect(tester.widget<OutlinedButton>(b).onPressed, isNull);
  });
}
