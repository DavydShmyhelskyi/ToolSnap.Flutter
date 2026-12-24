import 'detection_models.dart';

/// Стан завдання розпізнавання на сервері (`GET detection-jobs/{id}`).
enum DetectionJobState { pending, ready, failed, cancelled }

/// Відповідь сервера про розпізнавання: готовий результат або «ще триває».
class DetectionJobStatus {
  const DetectionJobStatus({
    required this.jobId,
    required this.state,
    this.detections = const [],
  });

  /// `null` — сервер старої версії без черги (результат одразу в POST).
  final String? jobId;
  final DetectionJobState state;
  final List<Detection> detections;
}

/// Чернетка розпізнавання в пам'яті телефона: зйомку вже відправлено, а результат ще
/// не підтвердили. Переживає блокування PIN і вихід з екрана (docs/ui-ux.md, К1).
class DetectionDraft {
  const DetectionDraft({
    required this.jobId,
    required this.mode,
    required this.session,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.detections,
    this.mocked = false,
    this.lowQuality = false,
  });

  final bool mocked;
  final bool lowQuality;

  factory DetectionDraft.fromJson(Map<String, Object?> json) => DetectionDraft(
    jobId: json['jobId'] as String,
    mode: CaptureMode.values.byName(json['mode'] as String),
    session: PhotoSession.fromJson(json['session'] as Map<String, Object?>),
    location: Location.fromJson(json['location'] as Map<String, Object?>),
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    mocked: json['mocked'] as bool? ?? false,
    lowQuality: json['lowQuality'] as bool? ?? false,
    detections: switch (json['detections']) {
      final List<Object?> list => [
        for (final item in list)
          Detection.fromJson(item! as Map<String, Object?>),
      ],
      _ => null,
    },
  );

  /// Скільки чернетка має сенс: потім фото й місце вже застаріли.
  static const lifetime = Duration(minutes: 30);

  final String jobId;
  final CaptureMode mode;
  final PhotoSession session;
  final Location location;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  /// `null` — сервер ще розпізнає.
  final List<Detection>? detections;

  bool get ready => detections != null;

  bool isExpired(DateTime now) => now.difference(createdAt) > lifetime;

  DetectionDraft withDetections(List<Detection> value) => DetectionDraft(
    jobId: jobId,
    mode: mode,
    session: session,
    location: location,
    latitude: latitude,
    longitude: longitude,
    createdAt: createdAt,
    detections: value,
    mocked: mocked,
    lowQuality: lowQuality,
  );

  DetectionResult toResult() => DetectionResult(
    mode: mode,
    session: session,
    location: location,
    detections: detections ?? const [],
    latitude: latitude,
    longitude: longitude,
    jobId: jobId,
    mocked: mocked,
    lowQuality: lowQuality,
  );

  Map<String, Object?> toJson() => {
    'jobId': jobId,
    'mode': mode.name,
    'session': session.toJson(),
    'location': location.toJson(),
    'latitude': latitude,
    'longitude': longitude,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'mocked': mocked,
    'lowQuality': lowQuality,
    'detections': detections?.map((d) => d.toJson()).toList(),
  };
}
