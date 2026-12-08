import '../../utils/json.dart';

enum TransferStatus {
  pending,
  accepted,
  rejected,
  cancelled,
  unknown;

  /// Сервер шле назву статусу рядком: `Pending`, `Accepted`, ...
  static TransferStatus parse(String value) => values.firstWhere(
    (status) => status.name == value.toLowerCase(),
    orElse: () => unknown,
  );
}

/// Передача інструменту між працівниками (`ToolTransferDto`).
class ToolTransfer {
  const ToolTransfer({
    required this.id,
    required this.toolAssignmentId,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    required this.initiatedAt,
    this.toolId,
    this.respondedAt,
  });

  factory ToolTransfer.fromJson(Map<String, Object?> json) => ToolTransfer(
    id: json['id'] as String,
    toolId: json['toolId'] as String?,
    toolAssignmentId: json['toolAssignmentId'] as String,
    fromUserId: json['fromUserId'] as String,
    toUserId: json['toUserId'] as String,
    status: TransferStatus.parse(json['status'] as String),
    initiatedAt: parseUtc(json['initiatedAt'] as String),
    respondedAt: parseUtcOrNull(json['respondedAt']),
  );

  final String id;

  /// Інструмент сервер бере з призначення, тож поле може бути порожнім.
  final String? toolId;
  final String toolAssignmentId;
  final String fromUserId;
  final String toUserId;
  final TransferStatus status;
  final DateTime initiatedAt;
  final DateTime? respondedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'toolId': toolId,
    'toolAssignmentId': toolAssignmentId,
    'fromUserId': fromUserId,
    'toUserId': toUserId,
    'status': status.name,
    'initiatedAt': initiatedAt.toIso8601String(),
    'respondedAt': respondedAt?.toIso8601String(),
  };
}

/// Тіло `POST tool-transfers`.
class InitiateTransferRequest {
  const InitiateTransferRequest({
    required this.fromUserId,
    required this.toUserId,
    required this.toolId,
  });

  final String fromUserId;
  final String toUserId;
  final String toolId;

  Map<String, Object?> toJson() => {
    'fromUserId': fromUserId,
    'toUserId': toUserId,
    'toolId': toolId,
  };
}

/// Користувач зі списку `GET users` (`UserDto`) — потрібен для вибору
/// отримувача та підпису імен у передачах.
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    this.email,
    required this.isActive,
    this.latitude,
    this.longitude,
  });

  factory AppUser.fromJson(Map<String, Object?> json) => AppUser(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String?,
    isActive: json['isActive'] as bool,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
  );

  final String id;
  final String fullName;

  /// Чужу пошту сервер працівникові не віддає, та й власної може не бути.
  final String? email;
  final bool isActive;

  /// Останнє відоме серверу місце користувача (може бути застарілим).
  final double? latitude;
  final double? longitude;

  Map<String, Object?> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'isActive': isActive,
    'latitude': latitude,
    'longitude': longitude,
  };
}
