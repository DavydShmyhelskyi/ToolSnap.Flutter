import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/models/tool_models.dart';

void main() {
  test(
    'кличка приходить з інструментом і з розпізнаванням і переживає запис',
    () {
      final tool = Tool.fromJson({
        'id': 't1',
        'modelId': 'm1',
        'serialNumber': 'A-1',
        'nickname': 'Жовтий',
        'toolStatusId': 's1',
        'price': 100,
        'createdAt': '2026-01-01T00:00:00Z',
      });
      final detection = Detection.fromJson({
        'toolType': 'дриль',
        'confidence': 0.9,
        'redFlagged': false,
        'nickname': 'Жовтий',
      });

      expect(
        Tool.fromJson(
          jsonDecode(jsonEncode(tool.toJson())) as Map<String, Object?>,
        ).nickname,
        'Жовтий',
      );
      expect(Detection.fromJson(detection.toJson()).nickname, 'Жовтий');
    },
  );
}
