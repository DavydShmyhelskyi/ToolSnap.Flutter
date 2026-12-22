import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/utils/tool_qr.dart';

void main() {
  test('розбирає код, який друкує панель', () {
    // Такий самий приклад перевіряє ToolSnap.Admin/src/features/tools/toolLabels.test.js.
    expect(
      parseToolQr('TOOLSNAP:TOOL:0F8FAD5B-D9CB-469F-A165-70867728950E'),
      '0f8fad5b-d9cb-469f-a165-70867728950e',
    );
  });

  test('чужі коди не приймає', () {
    for (final raw in [
      '',
      'https://example.com',
      'TOOLSNAP:TOOL:123',
      'TOOLSNAP:USER:0F8FAD5B-D9CB-469F-A165-70867728950E',
      'TOOLSNAP:TOOL:0F8FAD5B-D9CB-469F-A165-70867728950E/x',
    ]) {
      expect(parseToolQr(raw), isNull, reason: raw);
    }
  });
}
