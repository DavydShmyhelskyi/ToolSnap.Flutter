import 'dart:typed_data';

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
  const PickedPhoto({
    required this.name,
    required this.bytes,
    this.lowQuality = false,
  });

  /// Знімок прийнято після трьох невдалих спроб: дія піде з позначкою.
  final bool lowQuality;

  final String name;
  final Uint8List bytes;

  /// Камера й галерея віддають JPEG або PNG.
  String get contentType =>
      name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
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
    this.nickname,
  });

  factory Detection.fromJson(Map<String, Object?> json) => Detection(
    toolType: json['toolType'] as String? ?? '',
    brand: json['brand'] as String?,
    model: json['model'] as String?,
    nickname: json['nickname'] as String?,
    confidence: (json['confidence'] as num? ?? 0).toDouble(),
    redFlagged: json['redFlagged'] as bool? ?? false,
  );

  final String toolType;
  final String? brand;
  final String? model;

  /// Кличка, яку впізнала модель, або нічого. Працівник однаково підтверджує.
  final String? nickname;

  /// Впевненість моделі від 0 до 1.
  final double confidence;

  /// Модель сумнівається в результаті — потрібна увага користувача.
  final bool redFlagged;

  Map<String, Object?> toJson() => {
    'toolType': toolType,
    'brand': brand,
    'model': model,
    'nickname': nickname,
    'confidence': confidence,
    'redFlagged': redFlagged,
  };
}

/// Що взяти. [photoSessionId] — сесія, у якій фото вже розпізнано онлайн;
/// без неї (офлайн або вибір вручну) фото їдуть разом із дією.
class TakeRequest {
  const TakeRequest({
    required this.toolId,
    required this.locationId,
    this.dueAt,
    this.photoSessionId,
    this.latitude,
    this.longitude,
    this.confidence,
    this.redFlagged = false,
    this.photos = const [],
    this.manual = false,
    this.mocked = false,
    this.lowQuality = false,
    this.viaQr = false,
  });

  final String toolId;
  final String locationId;
  final DateTime? dueAt;
  final String? photoSessionId;
  final double? latitude;
  final double? longitude;
  final double? confidence;
  final bool redFlagged;
  final List<PickedPhoto> photos;
  final bool manual;
  final bool mocked;
  final bool lowQuality;

  /// Інструмент визначено за QR-наліпкою.
  final bool viaQr;

  Map<String, Object?> toData() => {
    'toolId': toolId,
    'locationId': locationId,
    'dueAt': dueAt?.toUtc().toIso8601String(),
    'photoSessionId': photoSessionId,
    'latitude': latitude,
    'longitude': longitude,
    'confidence': confidence,
    'redFlagged': redFlagged,
    'manual': manual,
    'isMocked': mocked,
    'lowQuality': lowQuality,
    if (viaQr) 'viaQr': true,
  };
}

/// Що повернути. Суму компенсації визначає адміністратор, тому працівник її
/// не передає.
class ReturnRequest {
  const ReturnRequest({
    required this.toolId,
    required this.locationId,
    this.damageNote,
    this.damagePhoto,
    this.photoSessionId,
    this.latitude,
    this.longitude,
    this.confidence,
    this.redFlagged = false,
    this.photos = const [],
    this.manual = false,
    this.mocked = false,
    this.lowQuality = false,
    this.viaQr = false,
  });

  final String toolId;
  final String locationId;

  /// Опис пошкодження; `null` — інструмент повернено цілим.
  final String? damageNote;
  final PickedPhoto? damagePhoto;
  final String? photoSessionId;
  final double? latitude;
  final double? longitude;
  final double? confidence;
  final bool redFlagged;
  final List<PickedPhoto> photos;
  final bool manual;
  final bool mocked;
  final bool lowQuality;

  /// Інструмент визначено за QR-наліпкою.
  final bool viaQr;

  Map<String, Object?> toData() => {
    'toolId': toolId,
    'locationId': locationId,
    'damaged': damageNote != null,
    'damageNote': damageNote,
    'photoSessionId': photoSessionId,
    'latitude': latitude,
    'longitude': longitude,
    'confidence': confidence,
    'redFlagged': redFlagged,
    'manual': manual,
    'isMocked': mocked,
    'lowQuality': lowQuality,
    if (viaQr) 'viaQr': true,
  };
}

/// Результат зйомки, з яким відкривається екран підтвердження.
class DetectionResult {
  const DetectionResult({
    required this.mode,
    required this.location,
    required this.detections,
    this.session,
    this.photos = const [],
    this.latitude,
    this.longitude,
    this.jobId,
    this.mocked = false,
    this.lowQuality = false,
    this.toolId,
    this.viaQr = false,
  });

  /// Інструмент із QR-наліпки чи з картки: вибирати його на підтвердженні вже не треба.
  final String? toolId;

  /// [toolId] прочитано з QR-наліпки.
  final bool viaQr;

  /// Телефон повідомив, що геопозиція підроблена.
  final bool mocked;

  /// Серед знімків є прийнятий з низькою якістю.
  final bool lowQuality;

  final CaptureMode mode;

  /// Завдання розпізнавання на сервері; є, коли результат з черги (чернетка).
  final String? jobId;

  /// Сесія розпізнавання; `null` — інструмент обирають вручну.
  final PhotoSession? session;

  /// Найближча локація — тут інструмент беруть або куди повертають.
  final Location location;

  /// Порожній список — вибір вручну.
  final List<Detection> detections;

  /// Знімки, що ще не на сервері (коли сесії немає).
  final List<PickedPhoto> photos;
  final double? latitude;
  final double? longitude;

  bool get manual => session == null;
}
