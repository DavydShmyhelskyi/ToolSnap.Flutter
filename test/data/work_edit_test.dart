import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnap_mobile/data/repositories/work_edit_repository.dart';

void main() {
  DateTime deadline(DateTime event) => WorkEditRepository.deadline(
    event,
    maxDays: 7,
    closeWorkingDay: 1,
    closeHour: 9,
  );

  test('крайній термін — раніша з двох меж', () {
    // Середина місяця: сім днів від події.
    expect(deadline(DateTime(2026, 12, 10, 14)), DateTime(2026, 12, 17, 23, 59, 59));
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
}
