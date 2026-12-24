import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/names.dart';

/// Додаткові модулі компанії — ті самі назви, що повертає сервер.
abstract final class Modules {
  static const workTime = 'work_time';
  static const workReport = 'work_report';
  static const toolRental = 'tool_rental';

  /// Рамка-підказка в камері; експериментальна, типово вимкнена.
  static const cameraContours = 'camera_contours';

  /// QR-наліпки; експериментальна функція, типово вимкнена.
  static const toolQr = 'tool_qr';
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
    this.manual = false,
    this.edited = false,
  });

  /// Позначки «додано вручну» та «змінено».
  final bool manual;
  final bool edited;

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
    manual: json['source'] == 'manual',
    edited: json['editedAt'] != null,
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
      final from = item.startedAt.isBefore(startedAt)
          ? startedAt
          : item.startedAt;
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
  if (hours == 0) return S.durationMinutesText('$minutes');
  return minutes == 0
      ? S.durationHoursText('$hours')
      : S.durationBothText('$hours', '$minutes');
}

/// Коментар до фотозвіту.
class WorkReportComment {
  const WorkReportComment({
    required this.authorName,
    required this.text,
    required this.createdAt,
  });

  factory WorkReportComment.fromJson(Map<String, Object?> json) =>
      WorkReportComment(
        authorName: json['authorName'] as String? ?? '—',
        text: json['text'] as String,
        createdAt: parseUtc(json['createdAt'] as String),
      );

  final String authorName;
  final String text;
  final DateTime createdAt;
}

/// Фотозвіт про роботу (`WorkReportDto`) або звіт, що ще чекає відправлення.
class WorkReport {
  const WorkReport({
    required this.id,
    required this.locationId,
    required this.occurredAt,
    required this.note,
    required this.status,
    required this.photoCount,
    this.comments = const [],
    this.pending = false,
    this.photoIds = const [],
    this.edited = false,
  });

  factory WorkReport.fromJson(Map<String, Object?> json) => WorkReport(
    id: json['id'] as String,
    locationId: json['locationId'] as String,
    occurredAt: parseUtc(json['occurredAt'] as String),
    note: json['note'] as String,
    status: json['status'] as String,
    photoCount: (json['photos'] as List<Object?>? ?? const []).length,
    photoIds: [
      for (final photo in json['photos'] as List<Object?>? ?? const [])
        (photo! as Map<String, Object?>)['id']! as String,
    ],
    edited: json['editedAt'] != null,
    comments: [
      for (final c in json['comments'] as List<Object?>? ?? const [])
        WorkReportComment.fromJson(c! as Map<String, Object?>),
    ],
  );

  static const submitted = 'submitted';
  static const accepted = 'accepted';
  static const needsInfo = 'needs_info';

  final List<String> photoIds;

  /// Позначка «відредаговано».
  final bool edited;

  final String id;
  final String locationId;
  final DateTime occurredAt;
  final String note;
  final String status;
  final int photoCount;
  final List<WorkReportComment> comments;
  final bool pending;
}

/// Позиція оренди: інструмент, виданий клієнту.
class RentalItem {
  const RentalItem({
    required this.id,
    required this.toolId,
    required this.title,
    this.handedOverAt,
    this.returnedAt,
    this.pending = false,
  });

  factory RentalItem.fromJson(Map<String, Object?> json) => RentalItem(
    id: json['id'] as String,
    toolId: json['toolId'] as String,
    title: [
      json['serialNumber'] as String?,
      if (json['toolTitle'] case final String title) prettyModel(title),
    ].nonNulls.where((x) => x.isNotEmpty).join(' · '),
    handedOverAt: parseUtcOrNull(json['handedOverAt']),
    returnedAt: parseUtcOrNull(json['returnedAt']),
  );

  final String id;
  final String toolId;
  final String title;
  final DateTime? handedOverAt;
  final DateTime? returnedAt;

  /// Позначку ще не відправлено на сервер.
  final bool pending;

  RentalItem copyWith({DateTime? handedOverAt, DateTime? returnedAt}) =>
      RentalItem(
        id: id,
        toolId: toolId,
        title: title,
        handedOverAt: handedOverAt ?? this.handedOverAt,
        returnedAt: returnedAt ?? this.returnedAt,
        pending: true,
      );
}

/// Відкрита оренда компанії (без контактів клієнта: вони лише в панелі).
class Rental {
  const Rental({
    required this.id,
    required this.renterName,
    required this.dueAt,
    required this.isOverdue,
    required this.items,
  });

  factory Rental.fromJson(Map<String, Object?> json) => Rental(
    id: json['id'] as String,
    renterName: json['renterName'] as String? ?? '—',
    dueAt: parseUtc(json['dueAt'] as String),
    isOverdue: json['isOverdue'] as bool? ?? false,
    items: [
      for (final item in json['items'] as List<Object?>? ?? const [])
        RentalItem.fromJson(item! as Map<String, Object?>),
    ],
  );

  final String id;
  final String renterName;
  final DateTime dueAt;
  final bool isOverdue;
  final List<RentalItem> items;
}
