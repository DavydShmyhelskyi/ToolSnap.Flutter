import '../../utils/json.dart';

/// Додаткові модулі компанії — ті самі назви, що повертає сервер.
abstract final class Modules {
  static const workTime = 'work_time';
  static const workReport = 'work_report';
  static const toolRental = 'tool_rental';
}

class WorkBreak {
  const WorkBreak({required this.startedAt, this.endedAt});

  factory WorkBreak.fromJson(Map<String, Object?> json) => WorkBreak(
    startedAt: parseUtc(json['startedAt'] as String),
    endedAt: parseUtcOrNull(json['endedAt']),
  );

  final DateTime startedAt;
  final DateTime? endedAt;

  bool get isOpen => endedAt == null;

  WorkBreak close(DateTime at) => WorkBreak(startedAt: startedAt, endedAt: at);
}

/// Робоча зміна (`WorkShiftDto`) або зміна, що ще чекає відправлення.
class WorkShift {
  const WorkShift({
    required this.id,
    required this.locationId,
    required this.startedAt,
    this.endedAt,
    this.breaks = const [],
    this.workedMinutes,
    this.needsReview = false,
    this.pending = false,
  });

  factory WorkShift.fromJson(Map<String, Object?> json) => WorkShift(
    id: json['id'] as String,
    locationId: json['locationId'] as String,
    startedAt: parseUtc(json['startedAt'] as String),
    endedAt: parseUtcOrNull(json['endedAt']),
    breaks: [
      for (final item in json['breaks'] as List<Object?>? ?? const [])
        WorkBreak.fromJson(item! as Map<String, Object?>),
    ],
    workedMinutes: json['workedMinutes'] as int?,
    needsReview: json['needsReview'] as bool? ?? false,
  );

  final String id;
  final String locationId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<WorkBreak> breaks;

  /// Підрахунок сервера (зміни, що ще не дійшли до нього, рахуємо самі).
  final int? workedMinutes;

  /// Відкрита понад 16 годин — адміністратор побачить її як забуту.
  final bool needsReview;

  /// Позначка ще не відправлена на сервер.
  final bool pending;

  bool get isOpen => endedAt == null;

  bool get onBreak => breaks.any((b) => b.isOpen);

  /// Відпрацьовано: до кінця зміни (або до [now]) мінус перерви.
  Duration worked(DateTime now) {
    final end = endedAt ?? now;
    var total = end.difference(startedAt);
    for (final item in breaks) {
      final from = item.startedAt.isBefore(startedAt) ? startedAt : item.startedAt;
      var to = item.endedAt ?? end;
      if (to.isAfter(end)) to = end;
      if (to.isAfter(from)) total -= to.difference(from);
    }
    return total.isNegative ? Duration.zero : total;
  }

  WorkShift copyWith({
    DateTime? endedAt,
    List<WorkBreak>? breaks,
    bool? pending,
  }) => WorkShift(
    id: id,
    locationId: locationId,
    startedAt: startedAt,
    endedAt: endedAt ?? this.endedAt,
    breaks: breaks ?? this.breaks,
    // Після локальної зміни підрахунок сервера вже не актуальний.
    workedMinutes: null,
    needsReview: needsReview,
    pending: pending ?? this.pending,
  );
}

/// «8 год 30 хв».
String formatDuration(Duration value) {
  final hours = value.inHours;
  final minutes = value.inMinutes % 60;
  if (hours == 0) return '$minutes хв';
  return minutes == 0 ? '$hours год' : '$hours год $minutes хв';
}
