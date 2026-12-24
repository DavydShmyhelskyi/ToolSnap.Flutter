import 'dart:convert';
import 'dart:typed_data';

import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/tool_models.dart';
import '../services/api_client.dart';
import '../sync/local_store.dart';
import '../sync/sections.dart';

/// Інструменти, їх призначення та фото — з локальної бази.
class ToolRepository {
  ToolRepository({required this._api, required this._store});

  final ApiClient _api;
  final LocalStore _store;

  List<Tool> _tools(bool Function(Map<String, Object?>) match) => [
    for (final record in _store.section(Sections.tools))
      if (match(record)) Tool.fromJson(record),
  ];

  /// Інструменти, які користувач узяв і ще не повернув.
  Future<Result<List<Tool>>> notReturned(String userId) =>
      _store.read(() => _tools((r) => r['holderId'] == userId));

  /// Усі інструменти компанії.
  Future<Result<List<Tool>>> all() => _store.read(() => _tools((_) => true));

  Future<Result<List<Tool>>> byIds(Iterable<String> ids) {
    final wanted = ids.toSet();
    return _store.read(() => _tools((r) => wanted.contains(r['id'])));
  }

  /// Уся історія «взяв / повернув» користувача.
  Future<Result<List<ToolAssignment>>> assignments(String userId) =>
      _store.read(() {
        final now = DateTime.now().toUtc();
        return [
          for (final r in _store.section(Sections.assignments))
            if (r['userId'] == userId)
              // Прострочення рахуємо на телефоні: без мережі воно теж настає.
              ToolAssignment.fromJson({
                ...r,
                'isOverdue':
                    r['returnedAt'] == null &&
                    (parseUtcOrNull(r['dueAt'])?.isBefore(now) ?? false),
              }),
        ];
      });

  /// Скільки вірити збереженому: фото могли замінити, а відсутнє — додати.
  static const _fresh = Duration(days: 7);
  static const _missing = Duration(days: 1);

  /// Фото «спереду» або `null`. Лишається на телефоні, зокрема й відповідь «фото немає»;
  /// зрідка звіряється із сервером, без зв'язку показуємо збережене.
  Future<Uint8List?> frontPhoto(String toolId) async {
    if (_store.demo) return null;
    final key = 'tool:$toolId';
    final (known, bytes) = _store.database.photo(key);
    if (known) {
      final at = _store.database.photoSavedAt(key);
      final age = at == null ? null : DateTime.now().difference(at);
      if (age != null && age < (bytes == null ? _missing : _fresh)) {
        return bytes;
      }
    }
    try {
      final json = await _api.get(
        'tool-photos/file?toolId=$toolId&photoTypeTitle=front',
      );
      final content = (json as Map<String, Object?>)['content'] as String?;
      final loaded = (content == null || content.isEmpty)
          ? null
          : base64Decode(content);
      _store.database.cachePhoto(key, loaded);
      return loaded;
    } on ApiException catch (e) {
      if (e.statusCode != 404) return bytes;
      _store.database.cachePhoto(key, null);
      return null;
    } on Exception {
      return bytes;
    }
  }
}
