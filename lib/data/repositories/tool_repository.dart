import 'dart:convert';
import 'dart:typed_data';

import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/tool_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Інструменти, їх призначення та фото.
class ToolRepository {
  ToolRepository({required this._api});

  final ApiClient _api;

  // Фото не змінюються протягом сесії; null = фото немає.
  final Map<String, Uint8List?> _photoCache = {};

  /// Скидає кеш фото після виходу з акаунта.
  void clear() => _photoCache.clear();

  /// Інструменти, які користувач узяв і ще не повернув.
  Future<Result<List<Tool>>> notReturned(String userId) => guard(
    () async => parseList(
      await _api.get('tools/not-returned/user/$userId'),
      Tool.fromJson,
    ),
  );

  /// Кілька інструментів одним запитом (сервер приймає до 200 id).
  Future<Result<List<Tool>>> byIds(Iterable<String> ids) => guard(() async {
    final unique = ids.toSet();
    if (unique.isEmpty) return <Tool>[];
    final query = unique.map((id) => 'ids=$id').join('&');
    return parseList(await _api.get('tools?$query'), Tool.fromJson);
  });

  /// Уся історія «взяв / повернув» користувача.
  Future<Result<List<ToolAssignment>>> assignments(String userId) => guard(
    () async => parseList(
      await _api.get('tool-assignments/user/$userId'),
      ToolAssignment.fromJson,
    ),
  );

  /// Непогашений борг користувача за пошкоджені чи втрачені інструменти.
  Future<Result<({num total, int count})>> debt(String userId) =>
      guard(() async {
        final json = await _api.get(
          'tool-valuations/worker/$userId/debt',
        ) as Map<String, Object?>;
        return (
          total: json['totalDebt'] as num? ?? 0,
          count: json['count'] as int? ?? 0,
        );
      });

  /// Фото «спереду» або `null`, якщо його немає чи воно не завантажилось.
  Future<Uint8List?> frontPhoto(String toolId) async {
    if (_photoCache.containsKey(toolId)) return _photoCache[toolId];
    try {
      final json = await _api.get(
        'tool-photos/file?toolId=$toolId&photoTypeTitle=front',
      );
      final content = (json as Map<String, Object?>)['content'] as String?;
      final bytes = (content == null || content.isEmpty)
          ? null
          : base64Decode(content);
      return _photoCache[toolId] = bytes;
    } on ApiException {
      // 404 — у інструмента немає фото; запам'ятовуємо, щоб не питати знову.
      return _photoCache[toolId] = null;
    } on Exception {
      return null;
    }
  }
}
