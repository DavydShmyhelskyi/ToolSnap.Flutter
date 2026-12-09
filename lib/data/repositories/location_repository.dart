import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../sync/local_store.dart';
import '../sync/sections.dart';

/// Локації компанії: склади та об'єкти.
class LocationRepository {
  LocationRepository({required this._store});

  final LocalStore _store;

  Future<Result<List<Location>>> all() => _store.read(
    () => parseList(_store.section(Sections.locations), Location.fromJson),
  );

  /// Скільки інструментів зараз лежить на кожній локації (id → кількість).
  /// Інструменти на руках у працівників сюди не входять.
  Future<Result<Map<String, int>>> toolCounts() => _store.read(() {
    final counts = <String, int>{};
    for (final tool in _store.section(Sections.tools)) {
      final locationId = tool['locationId'];
      if (locationId is String) {
        counts[locationId] = (counts[locationId] ?? 0) + 1;
      }
    }
    return counts;
  });
}
