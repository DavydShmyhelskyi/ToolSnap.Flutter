import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';

import '../fakes.dart';

void main() {
  late FakeServer server;

  /// Головна → «Повернути» → фото → розпізнавання → екран підтвердження.
  Future<void> openReturnConfirm(WidgetTester tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await tester.tap(find.text(S.returnTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();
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
  });

  testWidgets('пошкодження без опису не приймаємо', (tester) async {
    await openReturnConfirm(tester);

    await tapVisible(tester, find.text(S.damaged));
    await tapVisible(tester, find.text(S.confirm));

    expect(find.text(S.damageNoteRequired), findsOneWidget);
    expect(server.writes.where((w) => w.contains('return')), isEmpty);
  });

  /// Вмикає «пошкоджено» та вписує опис.
  Future<void> markDamaged(WidgetTester tester) async {
    await tapVisible(tester, find.text(S.damaged));
    await tester.enterText(
      find.widgetWithText(TextFormField, S.damageNote),
      '  Тріснув корпус  ',
    );
    await tester.pumpAndSettle();
  }

  testWidgets('пошкоджений інструмент іде в пакеті з описом і фото', (
    tester,
  ) async {
    await openReturnConfirm(tester);
    await markDamaged(tester);
    await tapVisible(tester, find.text(S.damagePhotoAdd));
    expect(find.text(S.damagePhotoRetake), findsOneWidget);
    await tapVisible(tester, find.text(S.confirm));

    expect(server.bodies['/tool-assignments/batch/return'], {
      'items': [
        {
          'toolAssignmentId': 'as-1',
          'locationId': 'loc-1',
          'returnedDetectedToolId': 'detected-0',
          'damaged': true,
          'damageNote': 'Тріснув корпус',
        },
      ],
    });
    // Фото йде окремим запитом уже після повернення.
    expect(server.damagePhotos, ['as-1']);
    expect(find.text(S.returnDone), findsOneWidget);

    // Інструмент зник зі списку; боргу немає, доки його не підтвердить
    // адміністратор.
    expect(find.text(S.noTools), findsOneWidget);
    expect(find.textContaining('Борг'), findsNothing);
  });

  testWidgets('фото пошкодження необов\'язкове і його можна прибрати', (
    tester,
  ) async {
    await openReturnConfirm(tester);
    await markDamaged(tester);
    await tapVisible(tester, find.text(S.damagePhotoAdd));
    await tapVisible(tester, find.byTooltip(S.damagePhotoRemove));
    expect(find.text(S.damagePhotoAdd), findsOneWidget);
    await tapVisible(tester, find.text(S.confirm));

    expect(server.damagePhotos, isEmpty);
    expect(find.text(S.returnDone), findsOneWidget);
  });

  testWidgets('якщо фото не надіслалось, повернення все одно збережено', (
    tester,
  ) async {
    server.damagePhotoFails = true;
    await openReturnConfirm(tester);
    await markDamaged(tester);
    await tapVisible(tester, find.text(S.damagePhotoAdd));
    await tapVisible(tester, find.text(S.confirm));

    expect(find.text(S.damagePhotoFailed), findsOneWidget);
    expect(find.text(S.noTools), findsOneWidget);
  });

  testWidgets('в історії видно позначку та опис пошкодження', (tester) async {
    await openReturnConfirm(tester);
    await markDamaged(tester);
    await tapVisible(tester, find.text(S.confirm));

    await openFromDrawer(tester, S.menuHistory);

    expect(find.text(S.historyReturnedDamaged), findsOneWidget);
    expect(find.textContaining(S.damageLine('Тріснув корпус')), findsOneWidget);
  });

  testWidgets('цілий інструмент повертається без ознаки пошкодження', (
    tester,
  ) async {
    await openReturnConfirm(tester);
    await tapVisible(tester, find.text(S.confirm));

    expect(server.bodies['/tool-assignments/batch/return'], {
      'items': [
        {
          'toolAssignmentId': 'as-1',
          'locationId': 'loc-1',
          'returnedDetectedToolId': 'detected-0',
        },
      ],
    });
    expect(server.damagePhotos, isEmpty);
    expect(find.textContaining('Борг'), findsNothing);
  });

  testWidgets('при взятті перемикача пошкодження немає', (tester) async {
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await tester.tap(find.text(S.takeTool));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.recognize));
    await tester.pumpAndSettle();

    expect(find.text(S.setDeadline), findsOneWidget);
    expect(find.text(S.damaged), findsNothing);
  });
}
