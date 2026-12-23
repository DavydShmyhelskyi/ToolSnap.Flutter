import '../../config/strings.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../models/work_models.dart';
import '../sync/labels.dart';
import '../sync/local_store.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';

/// Фотозвіти: звіт із фото стоїть у черзі, поки немає мережі, і йде, щойно
/// з'явиться зв'язок. Перегляд — з локальної копії разом із невідправленими.
class WorkReportRepository {
  WorkReportRepository({required this._store, required this._sync});

  final LocalStore _store;
  final SyncService _sync;

  static const maxPhotos = 10;

  Future<Result<List<WorkReport>>> reports() => _store.read(() {
    final reports = [
      for (final record in _store.section(Sections.workReports))
        WorkReport.fromJson(record),
    ];
    for (final action in _store.actions) {
      if (action.failed || action.type != ActionType.reportCreate) continue;
      reports.add(
        WorkReport(
          id: action.id,
          locationId: action.data['locationId']! as String,
          occurredAt: action.occurredAt,
          note: action.data['note']! as String,
          status: WorkReport.submitted,
          photoCount: (action.data['photoCount'] as int?) ?? 0,
          pending: true,
        ),
      );
    }
    reports.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return reports;
  });

  /// Інструмент, що зараз на руках у мене: «Перфоратор · BSH-0013».
  Future<List<({String id, String title})>> myTools() async {
    final me = _store.userId;
    if (me == null) return const [];
    final result = await _store.read(
      () => [
        for (final tool in _store.section(Sections.tools))
          if (tool['holderId'] == me)
            (
              id: tool['id']! as String,
              title: _store.toolLabel('', tool['id']).replaceFirst(': ', ''),
            ),
      ],
    );
    return result is Ok<List<({String id, String title})>>
        ? result.value
        : const [];
  }

  Future<Result<void>> create({
    required String locationId,
    required String locationName,
    required String note,
    required List<PickedPhoto> photos,
    List<String> toolIds = const [],
    double? latitude,
    double? longitude,
    void Function()? saved,
  }) => _sync.submit(
    () => _store.add(
      ActionType.reportCreate,
      {
        'locationId': locationId,
        'note': note,
        'toolIds': toolIds,
        'latitude': latitude,
        'longitude': longitude,
        // Лише для списку на телефоні, поки звіт не дійшов до сервера.
        'photoCount': photos.length,
      },
      label: S.actionOn(S.reportLabel, locationName),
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
    saved: saved,
  );

  Future<Result<void>> comment(
    String reportId,
    String text, {
    void Function()? saved,
    void Function()? refused,
  }) => _sync.submit(
    saved: saved,
    refused: refused,
    () => _store.add(ActionType.reportComment, {
      'reportId': reportId,
      'note': text,
    }, label: S.reportCommentLabel),
  );
}
