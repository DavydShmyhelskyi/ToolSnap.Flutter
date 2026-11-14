import 'dart:typed_data';

import '../../utils/json.dart';

/// Дія, заради якої робиться фото. Назва збігається з `ActionType.title`
/// на сервері.
enum CaptureMode { take, return_ }

extension CaptureModeTitle on CaptureMode {
  /// Назва для `GET action-types/by-title/{title}`.
  String get actionTitle => switch (this) {
    CaptureMode.take => 'take',
    CaptureMode.return_ => 'return',
  };
}

/// Фото, обране користувачем і ще не надіслане.
class PickedPhoto {
  const PickedPhoto({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Фотосесія (`PhotoSessionDto`): координати + тип дії.
class PhotoSession {
  const PhotoSession({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.actionTypeId,
  });

  factory PhotoSession.fromJson(Map<String, Object?> json) => PhotoSession(
    id: json['id'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    actionTypeId: json['actionTypeId'] as String,
  );

  final String id;
  final double latitude;
  final double longitude;
  final String actionTypeId;

  Map<String, Object?> toJson() => {
    'id': id,
    'latitude': latitude,
    'longitude': longitude,
    'actionTypeId': actionTypeId,
  };
}

/// Локація компанії (`LocationDto`) — склад або об'єкт.
class Location {
  const Location({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.isActive = true,
  });

  factory Location.fromJson(Map<String, Object?> json) => Location(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String?,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    isActive: json['isActive'] as bool? ?? true,
  );

  final String id;
  final String name;
  final String? address;
  final double latitude;
  final double longitude;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'isActive': isActive,
  };
}

/// Один розпізнаний Gemini інструмент: назви, а не ідентифікатори.
class Detection {
  const Detection({
    required this.toolType,
    required this.confidence,
    required this.redFlagged,
    this.brand,
    this.model,
  });

  factory Detection.fromJson(Map<String, Object?> json) => Detection(
    toolType: json['toolType'] as String? ?? '',
    brand: json['brand'] as String?,
    model: json['model'] as String?,
    confidence: (json['confidence'] as num? ?? 0).toDouble(),
    redFlagged: json['redFlagged'] as bool? ?? false,
  );

  final String toolType;
  final String? brand;
  final String? model;

  /// Впевненість моделі від 0 до 1.
  final double confidence;

  /// Модель сумнівається в результаті — потрібна увага користувача.
  final bool redFlagged;

  Map<String, Object?> toJson() => {
    'toolType': toolType,
    'brand': brand,
    'model': model,
    'confidence': confidence,
    'redFlagged': redFlagged,
  };
}

/// Елемент `POST detected-tools/batch`: підтверджене користувачем розпізнавання.
class DetectedToolRequest {
  const DetectedToolRequest({
    required this.photoSessionId,
    required this.toolTypeId,
    required this.confidence,
    required this.redFlagged,
    this.brandId,
    this.modelId,
    this.serialNumber,
  });

  final String photoSessionId;
  final String toolTypeId;
  final String? brandId;
  final String? modelId;
  final String? serialNumber;
  final double confidence;
  final bool redFlagged;

  Map<String, Object?> toJson() => {
    'photoSessionId': photoSessionId,
    'toolTypeId': toolTypeId,
    'brandId': brandId,
    'modelId': modelId,
    'serialNumber': serialNumber,
    'confidence': confidence,
    'redFlagged': redFlagged,
  };
}

/// Елемент `POST tool-assignments/batch`.
class TakeRequest {
  const TakeRequest({
    required this.takenDetectedToolId,
    required this.toolId,
    required this.userId,
    required this.locationId,
    this.dueAt,
  });

  final String takenDetectedToolId;
  final String toolId;
  final String userId;
  final String locationId;
  final DateTime? dueAt;

  Map<String, Object?> toJson() => {
    'takenDetectedToolId': takenDetectedToolId,
    'toolId': toolId,
    'userId': userId,
    'locationId': locationId,
    'dueAt': dueAt?.toUtc().toIso8601String(),
  };
}

/// Елемент `POST tool-assignments/batch/return`.
class ReturnRequest {
  const ReturnRequest({
    required this.toolAssignmentId,
    required this.locationId,
    required this.returnedDetectedToolId,
    this.damageNote,
  });

  final String toolAssignmentId;
  final String locationId;
  final String returnedDetectedToolId;

  /// Опис пошкодження; `null` — інструмент повернено цілим.
  final String? damageNote;

  /// Тіло одиночного `PATCH tool-assignments/{id}/return` — лише воно
  /// приймає ознаку й опис пошкодження. Суму компенсації визначає
  /// адміністратор, тому працівник її не передає.
  Map<String, Object?> toDamagedJson() => {
    'returnedLocationId': locationId,
    'returnedDetectedToolId': returnedDetectedToolId,
    'damaged': true,
    'damageNote': damageNote,
  };

  Map<String, Object?> toJson() => {
    'toolAssignmentId': toolAssignmentId,
    'locationId': locationId,
    'returnedDetectedToolId': returnedDetectedToolId,
  };
}

/// Результат зйомки, з яким відкривається екран підтвердження.
class DetectionResult {
  const DetectionResult({
    required this.mode,
    required this.session,
    required this.location,
    required this.detections,
  });

  final CaptureMode mode;
  final PhotoSession session;

  /// Найближча локація — тут інструмент беруть або куди повертають.
  final Location location;
  final List<Detection> detections;
}

/// Ідентифікатор збереженого розпізнавання (`DetectedToolDto.id`).
String detectedToolId(Map<String, Object?> json) => json['id'] as String;

/// Список ідентифікаторів з відповіді `detected-tools/batch`
/// у порядку елементів запиту.
List<String> detectedToolIds(Object? json) => parseList(json, detectedToolId);
