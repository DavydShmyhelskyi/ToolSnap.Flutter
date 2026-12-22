import 'package:flutter/foundation.dart';

import '../../data/repositories/tool_repository.dart';
import '../../data/repositories/work_time_repository.dart';
import '../../data/sync/local_store.dart';
import '../../utils/result.dart';
import '../history/history_view_model.dart';

/// Зведення для головного екрана. Лише те, що вже є на телефоні: сам екран мережі не чекає.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._store,
    required this._tools,
    required this._workTime,
    required this._history,
    required this._tracksTime,
  });

  static const _recentCount = 3;

  final LocalStore _store;
  final ToolRepository _tools;
  final WorkTimeRepository _workTime;
  final HistoryViewModel _history;

  /// Чи ввімкнено в компанії «Робочий час».
  final bool Function() _tracksTime;

  int held = 0;
  int overdue = 0;
  DateTime? shiftSince;
  List<HistoryItem> recent = const [];

  bool _disposed = false;

  Future<void> load() async {
    final user = _store.userId;
    if (user == null || !_store.hasData) return;
    final assigned = await _tools.assignments(user);
    if (assigned case Ok(:final value)) {
      final active = value.where((a) => a.isActive);
      held = active.length;
      overdue = active.where((a) => a.isOverdue).length;
    }
    shiftSince = _tracksTime() ? _workTime.openShift?.startedAt : null;
    await _history.load();
    recent = _history.items.take(_recentCount).toList();
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _history.dispose();
    super.dispose();
  }
}
