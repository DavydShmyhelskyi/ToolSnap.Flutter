import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/damage_models.dart';
import 'package:toolsnap_mobile/ui/core/outline_camera.dart';

import '../fakes.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
  });

  test('контур сервера перетворюється на шлях у полі 100×60', () {
    final path = outlinePath('M 6 46 L 94 46 C 94 10 6 10 6 46 Z');

    expect(path.getBounds().left, 6);
    expect(path.getBounds().right, 94);
  });

  test('вибір компанії визначає контур і обов\'язкові сторони', () {
    final set = ContourSet.fromJson({
      'contours': [
        {
          'id': 'c1',
          'kind': 'tool',
          'title': 'Дриль',
          'side': 'any',
          'path': 'M 0 0',
        },
      ],
      'choices': [
        {'toolTypeId': 'type-1', 'side': 'any', 'contourId': 'c1'},
      ],
      'rules': [
        {
          'vehicleCategoryId': 'cat-1',
          'sides': ['front'],
        },
      ],
    });

    expect(set.tool('type-1')!.title, 'Дриль');
    expect(set.tool('type-2'), isNull);
    expect(set.sides('cat-1'), ['front']);
    expect(set.sides('cat-2'), isNull);
  });

  testWidgets('репорт з картки інструмента: опис і фото обов\'язкові', (
    tester,
  ) async {
    final server = FakeServer();
    await pumpApp(tester, server: server, biometrics: FakeBiometricService());
    await openFromDrawer(tester, S.menuMyTools);
    await tester.tap(find.textContaining('BSH-0013').first);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(S.reportDamage));

    await tapVisible(tester, find.text(S.damageSend));
    expect(find.text(S.damageNoteRequired), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'тріснув корпус');
    await tapVisible(tester, find.text(S.damageSend));
    expect(find.text(S.damagePhotoRequired), findsOneWidget);

    await tapVisible(tester, find.text('${S.camera} (0)'));
    await tapVisible(tester, find.text(S.damageSend));

    expect(server.data('damage.report'), containsPair('stage', 'card'));
    expect(server.data('damage.report'), containsPair('severity', 'partial'));
    expect(server.files('damage.report'), ['photo image/jpeg']);
  });
}
