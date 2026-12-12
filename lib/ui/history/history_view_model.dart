import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/tool_models.dart';
import '../../data/models/transfer_models.dart';
import '../../data/models/vehicle_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/tool_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../utils/result.dart';

enum HistoryKind { took, returned, cancelled, sent, received }

/// Одна подія в стрічці історії.
class HistoryItem {
  const HistoryItem({
    required this.kind,
    required this.label,
    required this.at,
    this.vehicle = false,
    this.status,
    this.damaged = false,
    this.damageNote,
  });

  final HistoryKind kind;

  /// Назва інструмента або транспорту.
  final String label;

  /// Подія стосується транспорту.
  final bool vehicle;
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
    required this._vehicles,
  });

  final AuthRepository _auth;
  final ToolRepository _tools;
  final TransferRepository _transfers;
  final CatalogRepository _catalog;
  final VehicleRepository _vehicles;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  /// Події від найновішої до найстарішої.
  List<HistoryItem> items = const [];

  Future<void> load() async {
    final userId = _auth.user?.id;
    if (userId == null) return;

    final (assignments, sent, received, catalogResult, vehicleItems) = await (
      _tools.assignments(userId),
      _transfers.initiatedBy(userId),
      _transfers.receivedBy(userId),
      _catalog.load(),
      _vehicleHistory(userId),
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
          return '${catalog.typeTitle(tool)} · ${S.toolName(tool.nickname, tool.serialNumber)}';
        }

        items = [
          for (final a in assignments) ...[
            HistoryItem(
              kind: HistoryKind.took,
              label: label(a.toolId),
              at: a.takenAt,
            ),
            // Скасована видача закрита, але це не повернення.
            if (a.cancelledAt case final cancelledAt?)
              HistoryItem(
                kind: HistoryKind.cancelled,
                label: label(a.toolId),
                at: cancelledAt,
                damageNote: a.cancelReason,
              )
            else if (a.returnedAt case final returnedAt?)
              HistoryItem(
                kind: HistoryKind.returned,
                label: label(a.toolId),
                at: returnedAt,
                damaged: a.isDamaged,
                damageNote: a.damageNote,
              ),
          ],
          for (final t in sent)
            HistoryItem(
              kind: HistoryKind.sent,
              label: label(t.toolId),
              at: t.initiatedAt,
              status: t.status,
            ),
          for (final t in received)
            HistoryItem(
              kind: HistoryKind.received,
              label: label(t.toolId),
              at: t.respondedAt ?? t.initiatedAt,
              status: t.status,
            ),
          ...vehicleItems,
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

  /// Події з транспортом. Якщо щось не завантажилось, історію інструменту
  /// все одно показуємо.
  Future<List<HistoryItem>> _vehicleHistory(String userId) async {
    final (assigned, transferred, catalogResult) = await (
      _vehicles.assignments(userId),
      _vehicles.transfers(),
      _vehicles.catalog(),
    ).wait;
    final assignments = switch (assigned) {
      Ok(:final value) => value,
      Err() => const <VehicleAssignment>[],
    };
    final transfers = switch (transferred) {
      Ok(:final value) => value,
      Err() => const <VehicleTransfer>[],
    };

    final ids = {
      for (final a in assignments) a.vehicleId,
      for (final t in transfers) ?t.vehicleId,
    };
    final vehicles = <String, Vehicle>{
      for (final result in await Future.wait(ids.map(_vehicles.byId)))
        if (result case Ok(:final value)) value.id: value,
    };

    String label(String? vehicleId) {
      final vehicle = vehicles[vehicleId];
      if (vehicle == null) return S.unknownVehicle;
      final title = switch (catalogResult) {
        Ok(:final value) => value.title(vehicle.modelId),
        Err() => S.unknownVehicle,
      };
      return '$title · ${vehicle.plateNumber ?? S.noPlate}';
    }

    HistoryItem item(
      HistoryKind kind,
      String? vehicleId,
      DateTime at, [
      TransferStatus? status,
    ]) => HistoryItem(
      kind: kind,
      label: label(vehicleId),
      at: at,
      status: status,
      vehicle: true,
    );

    return [
      for (final a in assignments) ...[
        item(HistoryKind.took, a.vehicleId, a.takenAt),
        if (a.returnedAt case final returnedAt?)
          item(HistoryKind.returned, a.vehicleId, returnedAt),
      ],
      for (final t in transfers)
        if (t.fromUserId == userId)
          item(HistoryKind.sent, t.vehicleId, t.initiatedAt, t.status)
        else if (t.toUserId == userId)
          item(
            HistoryKind.received,
            t.vehicleId,
            t.respondedAt ?? t.initiatedAt,
            t.status,
          ),
    ];
  }
}
