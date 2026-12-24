import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/work_models.dart';
import '../sync/local_store.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';

/// Робочий час: позначки йдуть у чергу (працюють і без мережі), а зміни
/// для перегляду — з локальної копії, накладеної на невідправлені позначки.
class WorkTimeRepository {
  WorkTimeRepository({required this._store, required this._sync});

  final LocalStore _store;
  final SyncService _sync;

  static const _types = {
    ActionType.shiftStart,
    ActionType.shiftEnd,
    ActionType.breakStart,
    ActionType.breakEnd,
  };

  /// Мої зміни, новіші вгорі, з урахуванням ще не відправлених позначок.
  Future<Result<List<WorkShift>>> shifts() => _store.read(() => current());

  /// Відкрита зміна, якщо є.
  WorkShift? get openShift => current().where((s) => s.isOpen).firstOrNull;

  List<WorkShift> current() {
    final shifts = [
      for (final record in _store.section(Sections.workShifts))
        WorkShift.fromJson(record),
    ];

    for (final action in _store.actions) {
      if (action.failed || !_types.contains(action.type)) continue;
      final at = action.occurredAt;
      final index = shifts.indexWhere((s) => s.isOpen);
      switch (action.type) {
        case ActionType.shiftStart when index < 0:
          shifts.add(
            WorkShift(
              id: action.id,
              locationId: action.data['locationId']! as String,
              startedAt: at,
              pending: true,
            ),
          );
        case ActionType.shiftEnd when index >= 0:
          final open = shifts[index];
          shifts[index] = open.copyWith(
            endedAt: at,
            breaks: [for (final b in open.breaks) b.isOpen ? b.close(at) : b],
            pending: true,
          );
        case ActionType.breakStart when index >= 0 && !shifts[index].onBreak:
          final open = shifts[index];
          shifts[index] = open.copyWith(
            breaks: [
              ...open.breaks,
              WorkBreak(startedAt: at),
            ],
            pending: true,
          );
        case ActionType.breakEnd when index >= 0 && shifts[index].onBreak:
          final open = shifts[index];
          shifts[index] = open.copyWith(
            breaks: [for (final b in open.breaks) b.isOpen ? b.close(at) : b],
            pending: true,
          );
      }
    }

    shifts.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return shifts;
  }

  Future<Result<void>> start({
    required String locationId,
    required String locationName,
    double? latitude,
    double? longitude,
    DateTime? at,
  }) => _sync.submit(
    () => _store.add(
      ActionType.shiftStart,
      {'locationId': locationId, 'latitude': latitude, 'longitude': longitude},
      label: S.actionOn(S.shiftStart, locationName),
      at: at,
    ),
  );

  Future<Result<void>> end({
    double? latitude,
    double? longitude,
    DateTime? at,
  }) => _sync.submit(
    () => _store.add(
      ActionType.shiftEnd,
      {'latitude': latitude, 'longitude': longitude},
      label: S.shiftEnd,
      at: at,
    ),
  );

  Future<Result<void>> startBreak() => _sync.submit(
    () => _store.add(ActionType.breakStart, {}, label: S.breakStart),
  );

  Future<Result<void>> endBreak() => _sync.submit(
    () => _store.add(ActionType.breakEnd, {}, label: S.breakEnd),
  );
}
