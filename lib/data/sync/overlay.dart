import 'pending_action.dart';
import 'sections.dart';

typedef Record = Map<String, Object?>;

/// Накладає ще не відправлені дії на дані сервера, щоб екрани одразу бачили
/// зроблене. Самі дані не змінюються: відхилена дія просто зникає з накладки.
List<Record> applyPending(
  String section,
  List<Record> records,
  List<PendingAction> actions,
  List<Record> Function(String section) base,
) {
  var result = records;
  for (final action in actions) {
    if (action.failed) continue;
    result = _apply(section, result, action, base);
  }
  return result;
}

List<Record> _apply(
  String section,
  List<Record> records,
  PendingAction action,
  List<Record> Function(String section) base,
) {
  final data = action.data;
  final me = action.userId;
  final at = action.occurredAt.toUtc().toIso8601String();

  List<Record> change(bool Function(Record) match, Record values) => [
    for (final r in records) match(r) ? {...r, ...values} : r,
  ];
  List<Record> add(Record record) => [...records, record];
  bool isTool(Record r) => r['id'] == data['toolId'];
  bool isVehicle(Record r) => r['id'] == data['vehicleId'];

  switch ((action.type, section)) {
    case (ActionType.toolTake, Sections.tools):
      return change(isTool, {
        'holderId': me,
        'locationId': null,
        'takenLocationId': data['locationId'],
        'dueAt': data['dueAt'],
      });
    case (ActionType.toolTake, Sections.assignments):
      return add({
        'id': action.id,
        'toolId': data['toolId'],
        'userId': me,
        'takenAt': at,
        'returnedAt': null,
        'dueAt': data['dueAt'],
        'isOverdue': false,
      });

    case (ActionType.toolReturn, Sections.tools):
      return change(isTool, {
        'holderId': null,
        'locationId': data['locationId'],
        'takenLocationId': null,
        'dueAt': null,
      });
    case (ActionType.toolReturn, Sections.assignments):
      return change(
        (r) => r['toolId'] == data['toolId'] && r['returnedAt'] == null,
        {
          'returnedAt': at,
          'isDamaged': data['damaged'] ?? false,
          'damageNote': data['damageNote'],
        },
      );

    case (ActionType.toolTransfer, Sections.transfers):
      return add({
        'id': action.id,
        'toolId': data['toolId'],
        'toolAssignmentId': action.id,
        'fromUserId': me,
        'toUserId': data['toUserId'],
        'status': 'Pending',
        'initiatedAt': at,
        'respondedAt': null,
      });
    case (ActionType.transferAccept, Sections.transfers) ||
        (ActionType.vehicleTransferAccept, Sections.vehicleTransfers):
      return change((r) => r['id'] == data['transferId'], {
        'status': 'Accepted',
        'respondedAt': at,
      });
    case (ActionType.transferReject, Sections.transfers) ||
        (ActionType.vehicleTransferReject, Sections.vehicleTransfers):
      return change((r) => r['id'] == data['transferId'], {
        'status': 'Rejected',
        'respondedAt': at,
      });
    case (ActionType.transferCancel, Sections.transfers) ||
        (ActionType.vehicleTransferCancel, Sections.vehicleTransfers):
      // Щойно створену передачу телефон знає лише за дією, від якої залежить.
      final id = data['transferId'] ?? action.dependsOn;
      return change((r) => r['id'] == id, {
        'status': 'Cancelled',
        'respondedAt': at,
      });

    case (ActionType.transferAccept, Sections.tools):
      final transfer = _find(base(Sections.transfers), data['transferId']);
      return change((r) => r['id'] == transfer?['toolId'], {'holderId': me});
    case (ActionType.transferAccept, Sections.assignments):
      final transfer = _find(base(Sections.transfers), data['transferId']);
      if (transfer == null) return records;
      return add({
        'id': action.id,
        'toolId': transfer['toolId'],
        'userId': me,
        'takenAt': at,
        'returnedAt': null,
        'dueAt': null,
        'isOverdue': false,
      });

    case (ActionType.vehicleTake, Sections.vehicles):
      return change(isVehicle, {'holderId': me});
    case (ActionType.vehicleTake, Sections.vehicleAssignments):
      return add({
        'id': action.id,
        'vehicleId': data['vehicleId'],
        'userId': me,
        'takenAt': at,
        'returnedAt': null,
        'dueAt': data['dueAt'],
        'isOverdue': false,
      });
    case (ActionType.vehicleReturn, Sections.vehicles):
      return change(isVehicle, {'holderId': null});
    case (ActionType.vehicleReturn, Sections.vehicleAssignments):
      return change(
        (r) => r['vehicleId'] == data['vehicleId'] && r['returnedAt'] == null,
        {'returnedAt': at},
      );
    case (ActionType.vehicleTransfer, Sections.vehicleTransfers):
      return add({
        'id': action.id,
        'vehicleId': data['vehicleId'],
        'fromUserId': me,
        'toUserId': data['toUserId'],
        'status': 'Pending',
        'initiatedAt': at,
        'respondedAt': null,
      });
    case (ActionType.vehicleTransferAccept, Sections.vehicles):
      final transfer = _find(
        base(Sections.vehicleTransfers),
        data['transferId'],
      );
      return change((r) => r['id'] == transfer?['vehicleId'], {'holderId': me});
    case (ActionType.vehicleTransferAccept, Sections.vehicleAssignments):
      final transfer = _find(
        base(Sections.vehicleTransfers),
        data['transferId'],
      );
      if (transfer == null) return records;
      return add({
        'id': action.id,
        'vehicleId': transfer['vehicleId'],
        'userId': me,
        'takenAt': at,
        'returnedAt': null,
        'dueAt': null,
        'isOverdue': false,
      });

    case (ActionType.fuelAdd, Sections.fuelLogs):
      // Список заправок — від найновішої.
      return [
        {
          'id': action.id,
          'vehicleId': data['vehicleId'],
          'userId': me,
          'fuelKind': data['fuelKind'],
          'liters': data['liters'],
          'amount': data['amount'],
          'usageAtEvent': data['usage'],
          'status': 'Pending',
          'note': data['note'],
          'fueledAt': at,
        },
        ...records,
      ];

    case (ActionType.liabilityClaim, Sections.liabilities):
      return change((r) => r['id'] == data['liabilityId'], {
        'claim': {
          'id': action.id,
          'status': 'Pending',
          'description': data['description'],
          'submittedAt': at,
          'resolutionNote': null,
          'fileName': data['fileName'],
        },
      });

    default:
      return records;
  }
}

Record? _find(List<Record> records, Object? id) {
  for (final record in records) {
    if (record['id'] == id) return record;
  }
  return null;
}
