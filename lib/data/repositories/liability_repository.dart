import 'package:http_parser/http_parser.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../models/liability_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Матеріальна відповідальність: власні борги та квитанції про відшкодування.
class LiabilityRepository {
  LiabilityRepository({required this._api});

  /// Більший файл сервер не прийме.
  static const maxReceiptBytes = 10 * 1024 * 1024;

  final ApiClient _api;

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
  Future<Result<List<Liability>>> mine(String userId) => guard(
    () async => parseList(
      await _api.get('tool-valuations/worker/$userId/liabilities'),
      Liability.fromJson,
    ),
  );

  Future<Result<void>> sendReceipt({
    required String liabilityId,
    required String description,
    required PickedPhoto file,
  }) => guard(
    () => _api.postFile(
      'tool-valuations/liabilities/$liabilityId/claim',
      fields: {'Description': description},
      fileField: 'File',
      fileName: file.name,
      bytes: file.bytes,
      contentType:
          receiptType(file.name) ?? MediaType('application', 'octet-stream'),
    ),
    onApiError: S.receiptSendFailed,
  );
}
