import '../../utils/json.dart';

/// Репорт про пошкодження (`DamageReportDto`).
class DamageReport {
  const DamageReport({
    required this.id,
    required this.severity,
    required this.description,
    required this.status,
    required this.occurredAt,
    this.toolId,
    this.vehicleId,
    this.responsibleUserId,
    this.reportedByUserId,
    this.payer,
    this.amount,
    this.paidAt,
    this.decidedAt,
    this.hasInvoice = false,
    this.photoSessionId,
  });

  factory DamageReport.fromJson(Map<String, Object?> json) => DamageReport(
    id: json['id']! as String,
    toolId: json['toolId'] as String?,
    vehicleId: json['vehicleId'] as String?,
    responsibleUserId: json['responsibleUserId'] as String?,
    reportedByUserId: json['reportedByUserId'] as String?,
    severity: json['severity']! as String,
    description: json['description']! as String,
    status: json['status']! as String,
    occurredAt: parseUtc(json['occurredAt']! as String),
    payer: json['payer'] as String?,
    amount: json['amount'] as num?,
    paidAt: parseUtcOrNull(json['paidAt']),
    decidedAt: parseUtcOrNull(json['decidedAt']),
    hasInvoice: json['hasInvoice'] as bool? ?? false,
    photoSessionId: json['photoSessionId'] as String?,
  );

  final String id;
  final String? toolId;
  final String? vehicleId;
  final String? responsibleUserId;
  final String? reportedByUserId;

  /// `minor`, `partial` або `broken`.
  final String severity;
  final String description;

  /// `new`, `checking`, `repair`, `closed`, `rejected`.
  final String status;
  final DateTime occurredAt;
  final String? payer;
  final num? amount;
  final DateTime? paidAt;
  final DateTime? decidedAt;
  final bool hasInvoice;

  /// Сесія з фото пошкодження.
  final String? photoSessionId;

  bool get open =>
      status == 'new' || status == 'checking' || status == 'repair';
}

/// Контур-підказка для камери зі спільної бібліотеки.
/// Запасні контури на випадок, коли компанія свого не вибрала або телефон ще
/// не синхронізувався: камера завжди з підказкою, і без мережі теж.
const genericToolOutline =
    'M 10 12 L 10 6 L 20 6 M 80 6 L 90 6 L 90 12 '
    'M 90 48 L 90 54 L 80 54 M 20 54 L 10 54 L 10 48';
const genericVehicleOutline =
    'M 6 16 L 6 6 L 16 6 M 84 6 L 94 6 L 94 16 '
    'M 94 44 L 94 54 L 84 54 M 16 54 L 6 54 L 6 44';

class Contour {
  const Contour({
    required this.id,
    required this.kind,
    required this.title,
    required this.side,
    required this.path,
  });

  factory Contour.fromJson(Map<String, Object?> json) => Contour(
    id: json['id']! as String,
    kind: json['kind']! as String,
    title: json['title']! as String,
    side: json['side']! as String,
    path: json['path']! as String,
  );

  final String id;
  final String kind;
  final String title;
  final String side;

  /// SVG-шлях (`M L C Z`) у полі 100×60.
  final String path;
}

/// Бібліотека контурів і вибір компанії — зберігаються на телефоні.
class ContourSet {
  const ContourSet({
    this.contours = const [],
    this.choices = const [],
    this.rules = const [],
  });

  factory ContourSet.fromJson(Map<String, Object?> json) => ContourSet(
    contours: [
      for (final c in json['contours'] as List<Object?>? ?? const [])
        Contour.fromJson(c! as Map<String, Object?>),
    ],
    choices: [
      for (final c in json['choices'] as List<Object?>? ?? const [])
        c! as Map<String, Object?>,
    ],
    rules: [
      for (final r in json['rules'] as List<Object?>? ?? const [])
        r! as Map<String, Object?>,
    ],
  );

  final List<Contour> contours;
  final List<Map<String, Object?>> choices;
  final List<Map<String, Object?>> rules;

  Contour? _byId(Object? id) => contours.where((c) => c.id == id).firstOrNull;

  /// Контур сторони для категорії техніки.
  Contour? vehicle(String? categoryId, String side) => _byId(
    choices
        .where((c) => c['vehicleCategoryId'] == categoryId && c['side'] == side)
        .firstOrNull?['contourId'],
  );

  /// Контур типу інструмента.
  Contour? tool(String? toolTypeId) => _byId(
    choices
        .where((c) => toolTypeId != null && c['toolTypeId'] == toolTypeId)
        .firstOrNull?['contourId'],
  );

  /// Обов'язкові сторони категорії; `null` — типові.
  List<String>? sides(String? categoryId) => switch (rules
      .where((r) => r['vehicleCategoryId'] == categoryId)
      .firstOrNull?['sides']) {
    final List<Object?> sides => [for (final s in sides) s! as String],
    _ => null,
  };
}
