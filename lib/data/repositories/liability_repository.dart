import 'package:http_parser/http_parser.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../models/liability_models.dart';
import '../sync/local_store.dart';
import '../sync/pending_action.dart';
import '../sync/sections.dart';
import '../sync/sync_service.dart';

/// Матеріальна відповідальність: власні борги та квитанції про відшкодування.
class LiabilityRepository {
  LiabilityRepository({required this._store, required this._sync});

  /// Більший файл сервер не прийме.
  static const maxReceiptBytes = 10 * 1024 * 1024;

  final LocalStore _store;
  final SyncService _sync;

  /// Тип квитанції за розширенням або `null`, якщо сервер такий не приймає.
  static MediaType? receiptType(String fileName) =>
      switch (fileName.split('.').last.toLowerCase()) {
        'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
        'png' => MediaType('image', 'png'),
        'webp' => MediaType('image', 'webp'),
        'heic' => MediaType('image', 'heic'),
        'pdf' => MediaType('application', 'pdf'),
        _ => null,
      };

  /// Лише те, що підтвердив адміністратор.
  Future<Result<List<Liability>>> mine(String userId) => _store.read(
    () => parseList(_store.section(Sections.liabilities), Liability.fromJson),
  );

  Future<Result<void>> sendReceipt({
    required String liabilityId,
    required String description,
    required PickedPhoto file,
    void Function()? saved,
  }) => _sync.submit(
    () => _store.add(
      ActionType.liabilityClaim,
      {
        'liabilityId': liabilityId,
        'description': description,
        'fileName': file.name,
      },
      label: S.actionReceipt,
      files: [
        ActionFile(
          kind: ActionFile.receipt,
          name: file.name,
          contentType:
              receiptType(file.name)?.mimeType ?? 'application/octet-stream',
          bytes: file.bytes,
        ),
      ],
    ),
    saved: saved,
  );
}
