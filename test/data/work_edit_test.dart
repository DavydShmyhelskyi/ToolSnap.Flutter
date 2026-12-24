import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:toolsnap_mobile/data/models/detection_models.dart';
import 'package:toolsnap_mobile/utils/result.dart';
import 'package:toolsnap_mobile/data/repositories/work_edit_repository.dart';

import 'sync_rig.dart';

void main() {
  DateTime deadline(DateTime event) => WorkEditRepository.deadline(
    event,
    maxDays: 7,
    closeWorkingDay: 1,
    closeHour: 9,
  );

  test('крайній термін — раніша з двох меж', () {
    // Середина місяця: сім днів від події.
    expect(
      deadline(DateTime(2026, 12, 10, 14)),
      DateTime(2026, 12, 17, 23, 59, 59),
    );
    // 1 листопада 2026 — неділя: період закривається в понеділок 2-го о 9:00.
    expect(deadline(DateTime(2026, 10, 30, 8)), DateTime(2026, 11, 2, 9));
  });

  test('чернетка зберігає все потрібне для підтвердження', () {
    final draft = EditDraft(
      id: 'd1',
      kind: EditDraft.shiftEdit,
      title: 'Зміна',
      deadline: DateTime.utc(2026, 12, 17),
      data: {'shiftId': 's1', 'reason': 'забув'},
    );

    final restored = EditDraft.fromJson(draft.toJson());

    expect(restored.kind, EditDraft.shiftEdit);
    expect(restored.deadline, draft.deadline);
    expect(restored.data['reason'], 'забув');
  });

  EditDraft report() => EditDraft(
    id: 'rep',
    kind: EditDraft.report,
    title: 'Звіт',
    deadline: DateTime.utc(2026, 12, 17),
    data: {
      'reportId': 'rep',
      'note': 'щиток',
      'added': [
        for (var i = 0; i < 3; i++)
          WorkEditRepository.photoData(
            PickedPhoto(name: '$i.jpg', bytes: Uint8List(5)),
          ),
      ],
      'removed': ['old'],
    },
  );

  test('обрив посеред фото: повтор надсилає лише решту', () async {
    var uploads = 0;
    var drop = true;
    final rig = await syncRig(
      MockClient((q) async {
        if (q.url.path == '/sync') return accepted(q);
        if (q.method == 'DELETE') return http.Response('', 404);
        if (q.url.path.endsWith('/photos')) {
          if (drop && uploads == 2) throw http.ClientException('обрив');
          uploads++;
        }
        return http.Response('', 204);
      }),
    );
    final edits = WorkEditRepository(
      api: rig.api,
      store: rig.store,
      sync: rig.sync,
      prefs: rig.prefs,
    );

    expect((await edits.save(report()) as Ok<bool>).value, isFalse);
    drop = false;
    expect(await edits.confirm(edits.drafts.single), isA<Ok<void>>());

    expect(uploads, 3);
    expect(edits.drafts, isEmpty);
  });

  test('сервер тимчасово не працює: правка стає чернеткою', () async {
    final rig = await syncRig(MockClient((_) async => http.Response('', 503)));
    final edits = WorkEditRepository(
      api: rig.api,
      store: rig.store,
      sync: rig.sync,
      prefs: rig.prefs,
    );

    expect((await edits.save(report()) as Ok<bool>).value, isFalse);
    expect(edits.drafts.single.data['added'], hasLength(3));
  });
}
