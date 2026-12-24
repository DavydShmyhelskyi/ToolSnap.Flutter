import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/models/damage_models.dart';
import 'package:toolsnap_mobile/ui/core/outline_camera.dart';

import 'package:toolsnap_mobile/data/models/work_models.dart';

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

  test('запасні контури розбираються й лежать у полі 100×60', () {
    for (final data in [genericToolOutline, genericVehicleOutline]) {
      final bounds = outlinePath(data).getBounds();

      expect(bounds.isEmpty, isFalse);
      expect(bounds.right, lessThanOrEqualTo(100));
      expect(bounds.bottom, lessThanOrEqualTo(60));
    }
  });

  for (final enabled in [true, false]) {
    testWidgets(
      'знімок для взяття: рамка ${enabled ? 'є' : 'без перемикача не з\'являється'}',
      (tester) async {
        final photos = FakePhotoPickerService();
        await pumpApp(
          tester,
          server: FakeServer()..modules = [if (enabled) Modules.cameraContours],
          biometrics: FakeBiometricService(),
          photos: photos,
        );
        await tapVisible(tester, find.text(S.takeTool));

        await tapVisible(tester, find.text(S.camera));

        expect(photos.outlines, [S.tool]);
        expect(photos.framed, [enabled]);
      },
    );
  }
}
