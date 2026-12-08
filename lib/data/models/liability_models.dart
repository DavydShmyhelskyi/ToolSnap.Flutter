import '../../utils/json.dart';

/// Стан заявки про відшкодування.
enum ClaimStatus {
  pending,
  accepted,
  rejected,
  unknown;

  static ClaimStatus parse(String value) => values.firstWhere(
    (status) => status.name == value.toLowerCase(),
    orElse: () => unknown,
  );
}

/// Квитанція, яку працівник надіслав по боргу.
class LiabilityClaim {
  const LiabilityClaim({
    required this.id,
    required this.status,
    required this.description,
    required this.submittedAt,
    this.resolutionNote,
    this.fileName,
  });

  factory LiabilityClaim.fromJson(Map<String, Object?> json) => LiabilityClaim(
    id: json['id'] as String,
    status: ClaimStatus.parse(json['status'] as String),
    description: json['description'] as String,
    submittedAt: parseUtc(json['submittedAt'] as String),
    resolutionNote: json['resolutionNote'] as String?,
    fileName: json['fileName'] as String?,
  );

  final String id;
  final ClaimStatus status;
  final String description;
  final DateTime submittedAt;

  /// Відповідь адміністратора, зокрема причина відхилення.
  final String? resolutionNote;
  final String? fileName;
}

/// Підтверджений адміністратором запис про борг (`ToolLiabilityDto`).
class Liability {
  const Liability({
    required this.id,
    required this.status,
    required this.isDebt,
    required this.amount,
    required this.createdAt,
    this.toolId,
    this.note,
    this.damageNote,
    this.claim,
  });

  factory Liability.fromJson(Map<String, Object?> json) => Liability(
    id: json['id'] as String,
    toolId: json['toolId'] as String?,
    status: json['status'] as String,
    isDebt: json['isDebt'] as bool? ?? false,
    amount:
        json['compensationAmount'] as num? ??
        json['priceAtAssignment'] as num? ??
        0,
    note: json['note'] as String?,
    damageNote: json['damageNote'] as String?,
    createdAt: parseUtc(json['createdAt'] as String),
    claim: switch (json['claim']) {
      final Map<String, Object?> claim => LiabilityClaim.fromJson(claim),
      _ => null,
    },
  );

  final String id;
  final String? toolId;

  /// `Damaged`, `Lost`, `Compensated` або `WrittenOff`.
  final String status;

  /// Борг ще не погашено.
  final bool isDebt;
  final num amount;
  final String? note;
  final String? damageNote;
  final DateTime createdAt;
  final LiabilityClaim? claim;

  /// Квитанцію можна надіслати, доки борг є і жодна не чекає розгляду.
  bool get canSendReceipt => isDebt && claim?.status != ClaimStatus.pending;
}
