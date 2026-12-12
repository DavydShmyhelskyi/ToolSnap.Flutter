import 'dart:convert';

import 'package:http_parser/http_parser.dart';

import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/damage_models.dart';
import '../models/detection_models.dart';
import '../sync/local_store.dart';
import '../sync/labels.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Репорти про пошкодження (офлайн — через чергу) й контури камери.
class DamageRepository {
  DamageRepository({
    required this._api,
    required this._store,
    required this._sync,
  });

  final ApiClient _api;
  final LocalStore _store;
  final SyncService _sync;

  List<DamageReport> get all => [
    for (final record in _store.section(Sections.damageReports))
      DamageReport.fromJson(record),
  ];

  /// Невирішені репорти по інструменту чи техніці — попередження тому, хто бере.
  List<DamageReport> openFor({String? toolId, String? vehicleId}) => [
    for (final r in all)
      if (r.open &&
          ((toolId != null && r.toolId == toolId) ||
              (vehicleId != null && r.vehicleId == vehicleId)))
        r,
  ];

  ContourSet get contours {
    final stored = _store.database.meta(LocalStore.contoursKey);
    return stored == null
        ? const ContourSet()
        : ContourSet.fromJson(jsonDecode(stored) as Map<String, Object?>);
  }

  /// Обов'язкові знімки й контури для техніки за її категорією.
  ({List<String>? sides, Map<String, String> outlines}) vehiclePhotos(
    String vehicleId,
  ) {
    final modelId = _store.find(
      Sections.vehicles,
      vehicleId,
    )?['vehicleModelId'];
    final categoryId =
        _store.find(Sections.vehicleModels, modelId)?['vehicleCategoryId']
            as String?;
    final set = contours;
    return (
      sides: set.sides(categoryId),
      outlines: {
        for (final side in const ['front', 'back', 'left', 'right'])
          side: set.vehicle(categoryId, side)?.path ?? genericVehicleOutline,
        'dashboard': genericVehicleOutline,
      },
    );
  }

  /// Контур типу інструмента, вибраний компанією, інакше загальний.
  String toolOutline(String toolId) {
    final modelId = _store.find(Sections.tools, toolId)?['modelId'];
    final typeId = _store.find(Sections.models, modelId)?['toolTypeId'];
    return contours.tool(typeId as String?)?.path ?? genericToolOutline;
  }

  Future<Result<void>> report({
    required String stage,
    required String severity,
    required String description,
    required List<PickedPhoto> photos,
    String? toolId,
    String? vehicleId,
    String? type,
    String? place,
    int? usage,
  }) => _sync.submit(
    _store.add(
      ActionType.damageReport,
      {
        'toolId': toolId,
        'vehicleId': vehicleId,
        'stage': stage,
        'severity': severity,
        'description': description,
        'reportType': type,
        'place': place,
        'usage': usage,
      },
      label: S.reportDamage,
      files: [
        for (final photo in photos)
          ActionFile(
            kind: ActionFile.photo,
            name: photo.name,
            contentType: photo.contentType,
            bytes: photo.bytes,
          ),
      ],
    ),
  );

  /// «Продовжити взяття»: працівник знав про пошкодження.
  Future<void> acknowledge(String reportId) => _sync.submit(
    _store.add(ActionType.damageAcknowledge, {
      'damageReportId': reportId,
    }, label: S.damageKnown),
  );

  /// Рахунок за ремонт — пізніше, коли є зв'язок.
  Future<Result<void>> addInvoice(String reportId, PickedPhoto photo) =>
      guard(() async {
        await _api.postFile(
          'damage-reports/$reportId/invoice',
          fields: const {},
          fileField: 'File',
          fileName: photo.name,
          bytes: photo.bytes,
          contentType: MediaType.parse(photo.contentType),
        );
      });

  /// Останні троє, хто тримав інструмент (лише онлайн).
  Future<Result<List<({String name, DateTime takenAt})>>> holders(
    String toolId,
  ) => guard(() async {
    final rows = await _api.get('tools/$toolId/holders') as List<Object?>;
    return [
      for (final row in rows.cast<Map<String, Object?>>())
        (
          name: row['userName'] as String? ?? S.unknownUser,
          takenAt: DateTime.parse(row['takenAt']! as String).toUtc(),
        ),
    ];
  });
}
