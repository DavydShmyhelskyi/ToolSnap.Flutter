import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toolsnap_mobile/ui/core/theme.dart';

void main() {
  test('назви вікон такі ж жирні, як інші заголовки', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.dialogTheme.titleTextStyle?.fontWeight, FontWeight.w800);
      expect(theme.dialogTheme.titleTextStyle?.fontSize, 20);
    }
  });
}
