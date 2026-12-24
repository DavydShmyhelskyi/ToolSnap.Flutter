import '../../utils/json.dart';
import '../../utils/names.dart';
import 'transfer_models.dart';

/// Модель транспорту (`VehicleModelDto`): зв'язує бренд і категорію.
class VehicleModel {
  const VehicleModel({
    required this.id,
    required this.title,
    required this.brandId,
    required this.categoryId,
    required this.isGeneric,
  });

  factory VehicleModel.fromJson(Map<String, Object?> json) => VehicleModel(
    id: json['id'] as String,
    title: prettyModel(json['title'] as String),
    brandId: json['vehicleBrandId'] as String,
    categoryId: json['vehicleCategoryId'] as String,
    isGeneric: json['isGeneric'] as bool? ?? false,
  );

  final String id;
  final String title;
  final String brandId;
  final String categoryId;

  /// Службова модель-заглушка: конкретна модель невідома.
  final bool isGeneric;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'vehicleBrandId': brandId,
    'vehicleCategoryId': categoryId,
    'isGeneric': isGeneric,
  };
}

/// Позначка адміністратора: списану не бере ніхто, решту — після попередження.
enum VehicleMark {
  service,
  repair,
  writtenOff;

  static VehicleMark? parse(Object? value) => switch (value) {
    'service' => service,
    'repair' => repair,
    'written_off' => writtenOff,
    _ => null,
  };
}

/// Транспорт у результатах пошуку за номером (`VehicleSearchResultDto`).
class VehicleCard {
  const VehicleCard({
    required this.id,
    required this.modelId,
    this.plateNumber,
    this.vin,
    this.photoId,
    this.mark,
  });

  factory VehicleCard.fromJson(Map<String, Object?> json) => VehicleCard(
    id: json['id'] as String,
    plateNumber: json['plateNumber'] as String?,
    vin: json['vin'] as String?,
    modelId: json['vehicleModelId'] as String,
    photoId: json['photoId'] as String?,
    mark: VehicleMark.parse(json['mark']),
  );

  final String id;
  final String? plateNumber;
  final String? vin;
  final String modelId;
  final VehicleMark? mark;

  /// Фото для вибору «на око»; `null` — фото немає.
  final String? photoId;

  Map<String, Object?> toJson() => {
    'id': id,
    'plateNumber': plateNumber,
    'vin': vin,
    'vehicleModelId': modelId,
    'photoId': photoId,
  };
}

/// Транспорт (`VehicleDto`). Причіп чи навісне — теж окремий транспорт.
class Vehicle {
  const Vehicle({
    required this.id,
    required this.modelId,
    required this.price,
    this.plateNumber,
    this.vin,
    this.yearMade,
  });

  factory Vehicle.fromJson(Map<String, Object?> json) => Vehicle(
    id: json['id'] as String,
    modelId: json['vehicleModelId'] as String,
    plateNumber: json['plateNumber'] as String?,
    vin: json['vin'] as String?,
    yearMade: json['yearMade'] as int?,
    price: json['price'] as num? ?? 0,
  );

  final String id;
  final String modelId;
  final String? plateNumber;
  final String? vin;
  final int? yearMade;
  final num price;

  Map<String, Object?> toJson() => {
    'id': id,
    'vehicleModelId': modelId,
    'plateNumber': plateNumber,
    'vin': vin,
    'yearMade': yearMade,
    'price': price,
  };
}

/// Запис «взяв / повернув» для транспорту (`VehicleAssignmentDto`).
class VehicleAssignment {
  const VehicleAssignment({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.takenAt,
    required this.isOverdue,
    this.returnedAt,
    this.dueAt,
  });

  factory VehicleAssignment.fromJson(Map<String, Object?> json) =>
      VehicleAssignment(
        id: json['id'] as String,
        vehicleId: json['vehicleId'] as String,
        userId: json['userId'] as String,
        takenAt: parseUtc(json['takenAt'] as String),
        returnedAt: parseUtcOrNull(json['returnedAt']),
        dueAt: parseUtcOrNull(json['dueAt']),
        isOverdue: json['isOverdue'] as bool? ?? false,
      );

  final String id;
  final String vehicleId;
  final String userId;
  final DateTime takenAt;
  final DateTime? returnedAt;
  final DateTime? dueAt;
  final bool isOverdue;

  bool get isActive => returnedAt == null;

  Map<String, Object?> toJson() => {
    'id': id,
    'vehicleId': vehicleId,
    'userId': userId,
    'takenAt': takenAt.toIso8601String(),
    'returnedAt': returnedAt?.toIso8601String(),
    'dueAt': dueAt?.toIso8601String(),
    'isOverdue': isOverdue,
  };
}

/// Передача транспорту між працівниками (`VehicleTransferDto`).
class VehicleTransfer {
  const VehicleTransfer({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    required this.initiatedAt,
    this.vehicleId,
    this.respondedAt,
  });

  factory VehicleTransfer.fromJson(Map<String, Object?> json) =>
      VehicleTransfer(
        id: json['id'] as String,
        vehicleId: json['vehicleId'] as String?,
        fromUserId: json['fromUserId'] as String,
        toUserId: json['toUserId'] as String,
        status: TransferStatus.parse(json['status'] as String),
        initiatedAt: parseUtc(json['initiatedAt'] as String),
        respondedAt: parseUtcOrNull(json['respondedAt']),
      );

  final String id;
  final String? vehicleId;
  final String fromUserId;
  final String toUserId;
  final TransferStatus status;
  final DateTime initiatedAt;
  final DateTime? respondedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'vehicleId': vehicleId,
    'fromUserId': fromUserId,
    'toUserId': toUserId,
    'status': status.name,
    'initiatedAt': initiatedAt.toIso8601String(),
    'respondedAt': respondedAt?.toIso8601String(),
  };
}

/// Вид пального; [apiName] — назва значення серверного enum `FuelKind`.
enum FuelKind {
  diesel('Diesel'),
  petrol('Petrol'),
  gas('Gas'),
  electric('Electric'),
  adBlue('AdBlue');

  const FuelKind(this.apiName);

  final String apiName;

  static FuelKind parse(String value) => values.firstWhere(
    (kind) => kind.apiName.toLowerCase() == value.toLowerCase(),
    orElse: () => diesel,
  );
}

/// Статус запису про заправку: адміністратор підтверджує або відхиляє.
enum FuelLogStatus {
  pending,
  approved,
  rejected,
  unknown;

  static FuelLogStatus parse(String value) => values.firstWhere(
    (status) => status.name == value.toLowerCase(),
    orElse: () => unknown,
  );
}

/// Запис про заправку (`FuelLogDto`). Не враховується у витратах,
/// доки його не підтвердить адміністратор.
class FuelLog {
  const FuelLog({
    required this.id,
    required this.vehicleId,
    required this.userId,
    required this.kind,
    required this.liters,
    required this.amount,
    required this.status,
    required this.fueledAt,
    this.usageAtEvent,
    this.note,
  });

  factory FuelLog.fromJson(Map<String, Object?> json) => FuelLog(
    id: json['id'] as String,
    vehicleId: json['vehicleId'] as String,
    userId: json['userId'] as String,
    kind: FuelKind.parse(json['fuelKind'] as String),
    liters: json['liters'] as num,
    amount: json['amount'] as num,
    usageAtEvent: json['usageAtEvent'] as int?,
    status: FuelLogStatus.parse(json['status'] as String),
    note: json['note'] as String?,
    fueledAt: parseUtc(json['fueledAt'] as String),
  );

  final String id;
  final String vehicleId;
  final String userId;
  final FuelKind kind;
  final num liters;
  final num amount;

  /// Пробіг (км) або мотогодини на момент заправки.
  final int? usageAtEvent;
  final FuelLogStatus status;
  final String? note;
  final DateTime fueledAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'vehicleId': vehicleId,
    'userId': userId,
    'fuelKind': kind.apiName,
    'liters': liters,
    'amount': amount,
    'usageAtEvent': usageAtEvent,
    'status': status.name,
    'note': note,
    'fueledAt': fueledAt.toIso8601String(),
  };
}
