import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/ui/core/pin_pad.dart';

void main() {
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
