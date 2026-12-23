import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolsnap_mobile/config/strings.dart';
import 'package:toolsnap_mobile/data/repositories/auth_repository.dart';
import 'package:toolsnap_mobile/ui/core/pin_pad.dart';

import '../fakes.dart';

void main() {
  testWidgets('на малому екрані PIN вміщається без прокрутки', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568)
      ..padding = const FakeViewPadding(top: 24, bottom: 16)
      ..viewPadding = const FakeViewPadding(top: 24, bottom: 16);
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'access',
      'refresh_token': 'refresh',
    });
    SharedPreferences.setMockInitialValues({
      'current_user': jsonEncode(authJson()),
    });
    await pumpApp(
      tester,
      server: FakeServer(),
      biometrics: FakeBiometricService(),
      phoneSurface: false,
      autoPin: false,
    );
    final zero = find.byKey(const ValueKey('pin-0'));
    expect(tester.getBottomRight(zero).dy, lessThanOrEqualTo(552));
    await enterPin(tester, testPin);
    await enterPin(tester, testPin);
    tester.element(find.byType(Scaffold).first).read<AuthRepository>().lock();
    await tester.pumpAndSettle();
    expect(tester.getBottomRight(zero).dy, lessThanOrEqualTo(552));
    expect(
      tester.getBottomRight(find.text(S.forgotPin)).dy,
      lessThanOrEqualTo(552),
    );
  });

  testWidgets('у ландшафті всі цифри видно без прокрутки', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(740, 360);
    addTearDown(tester.view.reset);
    String? entered;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(),
          body: SingleChildScrollView(
            child: PinPad(onCompleted: (pin) => entered = pin),
          ),
        ),
      ),
    );
    for (final digit in ['1', '9', '0', '7']) {
      final key = find.byKey(ValueKey('pin-$digit'));
      expect(tester.getBottomRight(key).dy, lessThanOrEqualTo(360));
      await tester.tap(key);
      await tester.pump();
    }
    expect(entered, '1907');
  });
}
