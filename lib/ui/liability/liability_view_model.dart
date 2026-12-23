import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/liability_models.dart';
import '../../data/models/tool_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/liability_repository.dart';
import '../../data/repositories/tool_repository.dart';
import '../../utils/result.dart';

/// Запис про борг разом із назвою інструмента.
class LiabilityItem {
  const LiabilityItem({required this.liability, required this.toolLabel});

  final Liability liability;
  final String toolLabel;
}

class LiabilityViewModel extends ChangeNotifier {
  LiabilityViewModel({
    required this._auth,
    required this._liabilities,
    required this._tools,
    required this._catalog,
  });

  final AuthRepository _auth;
  final LiabilityRepository _liabilities;
  final ToolRepository _tools;
  final CatalogRepository _catalog;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  /// Спершу непогашені.
  List<LiabilityItem> items = const [];

  num get totalDebt => items
      .where((i) => i.liability.isDebt)
      .fold<num>(0, (sum, i) => sum + i.liability.amount);

  bool _disposed = false;

  Future<void> load() async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    final (result, catalogResult) = await (
      _liabilities.mine(userId),
      _catalog.load(),
    ).wait;

    switch (result) {
      case Ok(:final value):
        final toolsResult = await _tools.byIds([
          for (final l in value) ?l.toolId,
        ]);
        final tools = <String, Tool>{
          if (toolsResult case Ok(:final value))
            for (final t in value) t.id: t,
        };
        final catalog = switch (catalogResult) {
          Ok(:final value) => value,
          Err() => null,
        };
        String label(String? toolId) {
          final tool = tools[toolId];
          if (tool == null || catalog == null) return S.unknownTool;
          return '${catalog.typeTitle(tool)} · ${S.toolName(tool.nickname, tool.serialNumber)}';
        }

        items = [
          for (final debt in [true, false])
            for (final l in value.where((l) => l.isDebt == debt))
              LiabilityItem(liability: l, toolLabel: label(l.toolId)),
        ];
        _error = null;
      case Err(:final message):
        _error = message;
    }
    _loading = false;
    _notify();
  }

  /// Повертає текст помилки або `null`, якщо квитанцію надіслано.
  Future<String?> send(
    Liability liability,
    String description,
    PickedPhoto file, {
    void Function()? saved,
  }) async {
    final result = await _liabilities.sendReceipt(
      liabilityId: liability.id,
      description: description,
      file: file,
      saved: saved,
    );
    if (result case Err(:final message)) return message;
    await load();
    return null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
