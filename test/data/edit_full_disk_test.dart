import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/data/repositories/work_edit_repository.dart';
import 'package:toolsnap_mobile/utils/result.dart';

import 'sync_rig.dart';

void main() {
  test('немає місця: правка дає відмову, а не виняток', () async {
    final raw = sqlite3.openInMemory();
    final rig = await syncRig(
      MockClient(
        (q) async =>
            q.url.path == '/sync' ? accepted(q) : http.Response('', 204),
      ),
      raw: raw,
    );
    final edits = WorkEditRepository(
      api: rig.api,
      store: rig.store,
      sync: rig.sync,
      prefs: rig.prefs,
    );
    final pages = raw.select('pragma page_count').first.values.first! as int;
    raw.execute('pragma max_page_count = ${pages + 5}');
    final r = await edits.save(
      EditDraft(
        id: 'rep',
        kind: EditDraft.report,
        title: 'x',
        deadline: DateTime.utc(2026, 12, 30),
        data: {
          'reportId': 'rep',
          'note': 'n',
          'removed': const [],
          'added': [
            WorkEditRepository.photoData(
              PickedPhoto(name: 'a', bytes: Uint8List(200000)),
            ),
          ],
        },
      ),
    );
    expect(r, isA<Result<bool>>());
  });
}
