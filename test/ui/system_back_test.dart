import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/data/local/local_database.dart';
import 'package:toolsnap_mobile/data/repositories/detection_draft_store.dart';
import 'package:toolsnap_mobile/routing/routes.dart';
import 'package:toolsnap_mobile/ui/damage/report_screen.dart';
import 'package:toolsnap_mobile/ui/home/home_screen.dart';

import '../fakes.dart';

/// Системна кнопка «Назад» і повернення після закриття застосунку.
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
    server = FakeServer();
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    server: server,
    biometrics: FakeBiometricService(),
    database: LocalDatabase.inMemory(),
  );

  testWidgets('відкрите меню на головній: «Назад» дістається застосунку', (
    tester,
  ) async {
    // Android 13+ питає «Назад» у застосунку, лише коли той про це попросив.
    bool? handles;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handles = call.arguments as bool;
        }
        return null;
      },
    );
    await start(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final home = tester.state<ScaffoldState>(find.byType(Scaffold).first);

    home.openDrawer();
    await tester.pumpAndSettle();
    expect(handles, isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(home.isDrawerOpen, isFalse);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(handles, isFalse, reason: 'без меню «Назад» згортає застосунок');
  });

  for (final route in [Routes.map, Routes.history, Routes.profile]) {
    testWidgets('«Назад» з $route веде на головну', (tester) async {
      await start(tester);
      GoRouter.of(tester.element(find.byType(HomeScreen))).go(route);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsNothing);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    });
  }

  testWidgets('репорт, перерваний закриттям застосунку, відкривається сам', (
    tester,
  ) async {
    await start(tester);
    final drafts = tester
        .element(find.byType(HomeScreen))
        .read<DetectionDraftStore>();
    expect(drafts.unfinishedRoute, isNull);
    const target = DamageTarget(
      stage: 'card',
      toolId: 'tool-1',
      title: 'Дриль',
    );

    drafts.saveReport({
      ...target.toJson(),
      'severity': 'partial',
      'type': 'damage',
      'description': 'тріснув корпус',
      'place': '',
      'usage': '',
    });

    expect(drafts.unfinishedRoute, Routes.damageReport);
    drafts.clearReport();
    expect(drafts.unfinishedRoute, isNull);
  });
}
