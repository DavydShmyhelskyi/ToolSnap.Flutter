import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/tool_models.dart';
import '../../data/models/transfer_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/tool_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../utils/result.dart';

enum HistoryKind { took, returned, sent, received }

/// Одна подія в стрічці історії.
class HistoryItem {
  const HistoryItem({
    required this.kind,
    required this.toolLabel,
    required this.at,
    this.status,
    this.damaged = false,
    this.damageNote,
  });

  final HistoryKind kind;
  final String toolLabel;
  final DateTime at;

  /// Статус — лише для передач.
  final TransferStatus? status;

  /// Повернення з пошкодженням та його опис.
  final bool damaged;
  final String? damageNote;
}

class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel({
    required this._auth,
    required this._tools,
    required this._transfers,
    required this._catalog,
  });

  final AuthRepository _auth;
  final ToolRepository _tools;
  final TransferRepository _transfers;
  final CatalogRepository _catalog;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  /// Події від найновішої до найстарішої.
  List<HistoryItem> items = const [];

  Future<void> load() async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    final (assignments, sent, received, catalogResult) = await (
      _tools.assignments(userId),
      _transfers.initiatedBy(userId),
      _transfers.receivedBy(userId),
      _catalog.load(),
    ).wait;

    switch ((assignments, sent, received)) {
      case (
        Ok(value: final assignments),
        Ok(value: final sent),
        Ok(value: final received),
      ):
        // Один пакетний запит замість окремого на кожен інструмент.
        final toolsResult = await _tools.byIds([
          for (final a in assignments) a.toolId,
          for (final t in [...sent, ...received]) ?t.toolId,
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
          return '${catalog.typeTitle(tool)} · ${S.serial(tool.serialNumber)}';
        }

        items = [
          for (final a in assignments) ...[
            HistoryItem(
              kind: HistoryKind.took,
              toolLabel: label(a.toolId),
              at: a.takenAt,
            ),
            if (a.returnedAt case final returnedAt?)
              HistoryItem(
                kind: HistoryKind.returned,
                toolLabel: label(a.toolId),
                at: returnedAt,
                damaged: a.isDamaged,
                damageNote: a.damageNote,
              ),
          ],
          for (final t in sent)
            HistoryItem(
              kind: HistoryKind.sent,
              toolLabel: label(t.toolId),
              at: t.initiatedAt,
              status: t.status,
            ),
          for (final t in received)
            HistoryItem(
              kind: HistoryKind.received,
              toolLabel: label(t.toolId),
              at: t.respondedAt ?? t.initiatedAt,
              status: t.status,
            ),
        ]..sort((a, b) => b.at.compareTo(a.at));
        _error = null;
      case (Err(:final message), _, _) ||
          (_, Err(:final message), _) ||
          (_, _, Err(:final message)):
        _error = message;
    }
    _loading = false;
    notifyListeners();
  }
}
