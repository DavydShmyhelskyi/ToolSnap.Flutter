import 'dart:math';
import 'dart:typed_data';

import '../../utils/json.dart';

/// Типи дій — ті самі рядки, що чекає `POST sync`.
abstract final class ActionType {
  static const toolTake = 'tool.take';
  static const toolReturn = 'tool.return';
  static const toolTransfer = 'tool.transfer';
  static const transferAccept = 'transfer.accept';
  static const transferReject = 'transfer.reject';
  static const transferCancel = 'transfer.cancel';
  static const vehicleTake = 'vehicle.take';
  static const vehicleReturn = 'vehicle.return';
  static const vehicleTransfer = 'vehicle.transfer';
  static const vehicleTransferAccept = 'vehicleTransfer.accept';
  static const vehicleTransferReject = 'vehicleTransfer.reject';
  static const vehicleTransferCancel = 'vehicleTransfer.cancel';
  static const fuelAdd = 'fuel.add';
  static const liabilityClaim = 'liability.claim';
  static const shiftStart = 'shift.start';
  static const shiftEnd = 'shift.end';
  static const breakStart = 'break.start';
  static const breakEnd = 'break.end';
  static const reportCreate = 'report.create';
  static const reportComment = 'report.comment';
  static const rentalHandover = 'rental.handover';
  static const rentalReturn = 'rental.return';
  static const damageReport = 'damage.report';
  static const damageAcknowledge = 'damage.acknowledge';
}

/// Файл, що їде разом із дією: знімок, фото пошкодження або чек.
class ActionFile {
  const ActionFile({
    required this.kind,
    required this.name,
    required this.contentType,
    required this.bytes,
  });

  static const photo = 'photo';
  static const damage = 'damage';
  static const receipt = 'receipt';

  final String kind;
  final String name;
  final String contentType;
  final Uint8List bytes;
}

/// Дія в черзі телефона: чекає відправлення або вже відхилена сервером.
class PendingAction {
  const PendingAction({
    required this.id,
    required this.userId,
    required this.type,
    required this.occurredAt,
    required this.data,
    required this.label,
    this.dependsOn,
    this.failed = false,
    this.resendable = false,
    this.error,
    this.holderName,
    this.holderSince,
  });

  factory PendingAction.fromJson(Map<String, Object?> json) => PendingAction(
    id: json['id'] as String,
    userId: json['userId'] as String,
    type: json['type'] as String,
    occurredAt: parseUtc(json['occurredAt'] as String),
    data: (json['data'] as Map<String, Object?>),
    label: json['label'] as String,
    dependsOn: json['dependsOn'] as String?,
    failed: json['failed'] as bool? ?? false,
    resendable: json['resendable'] as bool? ?? false,
    error: json['error'] as String?,
    holderName: json['holderName'] as String?,
    holderSince: parseUtcOrNull(json['holderSince']),
  );

  /// UUID, який дає телефон: повторна відправка не створює дублікатів.
  final String id;
  final String userId;
  final String type;
  final DateTime occurredAt;
  final Map<String, Object?> data;

  /// Що зроблено — для списку черги: «Взяти: Перфоратор · BSH-0013».
  final String label;
  final String? dependsOn;

  /// Сервер відхилив: лишається в списку «Не пройшли», доки не прибрати.
  final bool failed;

  /// Сервер відкинув запит, а рішення про саму дію не записав: її можна надіслати знову.
  final bool resendable;
  final String? error;
  final String? holderName;
  final DateTime? holderSince;

  PendingAction rejected({
    String? error,
    String? holderName,
    DateTime? holderSince,
    bool resendable = false,
  }) => PendingAction(
    id: id,
    userId: userId,
    type: type,
    occurredAt: occurredAt,
    data: data,
    label: label,
    dependsOn: dependsOn,
    failed: true,
    resendable: resendable,
    error: error,
    holderName: holderName,
    holderSince: holderSince,
  );

  /// Знову в черзі, з тим самим номером і часом.
  PendingAction requeued() => PendingAction(
    id: id,
    userId: userId,
    type: type,
    occurredAt: occurredAt,
    data: data,
    label: label,
    dependsOn: dependsOn,
  );

  /// Без попередньої дії, якої сервер не бачив і вже не побачить.
  PendingAction detached() => PendingAction(
    id: id,
    userId: userId,
    type: type,
    occurredAt: occurredAt,
    data: data,
    label: label,
    failed: failed,
    resendable: resendable,
    error: error,
    holderName: holderName,
    holderSince: holderSince,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'userId': userId,
    'type': type,
    'occurredAt': occurredAt.toUtc().toIso8601String(),
    'data': data,
    'label': label,
    'dependsOn': dependsOn,
    'failed': failed,
    'resendable': resendable,
    'error': error,
    'holderName': holderName,
    'holderSince': holderSince?.toUtc().toIso8601String(),
  };
}

/// Випадковий UUID версії 4.
String newUuid([Random? random]) {
  final source = random ?? Random.secure();
  final bytes = [for (var i = 0; i < 16; i++) source.nextInt(256)];
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')]
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
