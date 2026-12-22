import 'dart:typed_data';

import '../../utils/json.dart';
import '../../utils/names.dart';

/// Запис довідника з назвою: тип інструменту або бренд
/// (`ToolTypeDto`, `BrandDto`).
class TitledItem {
  const TitledItem({required this.id, required this.title});

  factory TitledItem.fromJson(Map<String, Object?> json) =>
      TitledItem(id: json['id'] as String, title: json['title'] as String);

  /// Бренд: назва як у виробника.
  factory TitledItem.modelNamed(Map<String, Object?> json) => TitledItem(
    id: json['id'] as String,
    title: prettyModel(json['title'] as String),
  );

  final String id;
  final String title;

  Map<String, Object?> toJson() => {'id': id, 'title': title};
}

/// Модель інструменту (`ModelDto`): зв'язує бренд і тип.
class ToolModel {
  const ToolModel({
    required this.id,
    required this.title,
    required this.brandId,
    required this.toolTypeId,
    required this.isGeneric,
  });

  factory ToolModel.fromJson(Map<String, Object?> json) => ToolModel(
    id: json['id'] as String,
    title: prettyModel(json['title'] as String),
    brandId: json['brandId'] as String,
    toolTypeId: json['toolTypeId'] as String,
    isGeneric: json['isGeneric'] as bool? ?? false,
  );

  final String id;
  final String title;
  final String brandId;
  final String toolTypeId;

  /// Службова модель-заглушка типу: конкретна модель невідома.
  final bool isGeneric;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'brandId': brandId,
    'toolTypeId': toolTypeId,
    'isGeneric': isGeneric,
  };
}

/// Інструмент (`ToolDto`). Тип і бренд сервер виводить з моделі,
/// тому вони можуть бути відсутні.
class Tool {
  const Tool({
    required this.id,
    required this.modelId,
    required this.toolStatusId,
    required this.price,
    required this.createdAt,
    this.toolTypeId,
    this.brandId,
    this.serialNumber,
    this.nickname,
  });

  factory Tool.fromJson(Map<String, Object?> json) => Tool(
    id: json['id'] as String,
    toolTypeId: json['toolTypeId'] as String?,
    brandId: json['brandId'] as String?,
    modelId: json['modelId'] as String,
    serialNumber: json['serialNumber'] as String?,
    nickname: json['nickname'] as String?,
    toolStatusId: json['toolStatusId'] as String,
    price: json['price'] as num,
    createdAt: parseUtc(json['createdAt'] as String),
  );

  final String id;
  final String? toolTypeId;
  final String? brandId;
  final String modelId;
  final String? serialNumber;

  /// Кличка від адміністратора, унікальна в компанії.
  final String? nickname;
  final String toolStatusId;
  final num price;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'toolTypeId': toolTypeId,
    'brandId': brandId,
    'modelId': modelId,
    'serialNumber': serialNumber,
    'nickname': nickname,
    'toolStatusId': toolStatusId,
    'price': price,
    'createdAt': createdAt.toIso8601String(),
  };
}

/// Запис «взяв / повернув» (`ToolAssignmentDto`).
class ToolAssignment {
  const ToolAssignment({
    required this.id,
    required this.toolId,
    required this.userId,
    required this.takenAt,
    required this.isOverdue,
    this.returnedAt,
    this.dueAt,
    this.isDamaged = false,
    this.damageNote,
    this.cancelledAt,
    this.cancelReason,
  });

  factory ToolAssignment.fromJson(Map<String, Object?> json) => ToolAssignment(
    id: json['id'] as String,
    toolId: json['toolId'] as String,
    userId: json['userId'] as String,
    takenAt: parseUtc(json['takenAt'] as String),
    returnedAt: parseUtcOrNull(json['returnedAt']),
    dueAt: parseUtcOrNull(json['dueAt']),
    isOverdue: json['isOverdue'] as bool? ?? false,
    isDamaged: json['isDamaged'] as bool? ?? false,
    damageNote: json['damageNote'] as String?,
    cancelledAt: parseUtcOrNull(json['cancelledAt']),
    cancelReason: json['cancelReason'] as String?,
  );

  final String id;
  final String toolId;
  final String userId;
  final DateTime takenAt;
  final DateTime? returnedAt;
  final DateTime? dueAt;
  final bool isOverdue;

  /// Інструмент повернено пошкодженим; [damageNote] — опис від працівника.
  final bool isDamaged;
  final String? damageNote;

  /// Видачу скасував адміністратор як помилкову.
  final DateTime? cancelledAt;
  final String? cancelReason;

  bool get isActive => returnedAt == null;

  /// До дедлайну менше години — як поріг серверного нагадування.
  bool get isDueSoon {
    final due = dueAt;
    if (due == null || isOverdue) return false;
    final left = due.difference(DateTime.now().toUtc());
    return !left.isNegative && left < const Duration(hours: 1);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'toolId': toolId,
    'userId': userId,
    'takenAt': takenAt.toIso8601String(),
    'returnedAt': returnedAt?.toIso8601String(),
    'dueAt': dueAt?.toIso8601String(),
    'isDamaged': isDamaged,
    'damageNote': damageNote,
    'cancelledAt': cancelledAt?.toIso8601String(),
    'cancelReason': cancelReason,
    'isOverdue': isOverdue,
  };
}

/// Фото інструменту (`ToolPhotoFileDto`); вміст сервер шле в base64.
class ToolPhotoFile {
  const ToolPhotoFile({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;
}
