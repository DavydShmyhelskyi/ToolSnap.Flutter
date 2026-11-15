import '../../utils/json.dart';
import '../../utils/result.dart';
import '../models/detection_models.dart';
import '../services/api_client.dart';
import 'guard.dart';

/// Локації компанії: склади та об'єкти.
class LocationRepository {
  LocationRepository({required this._api});

  final ApiClient _api;

  Future<Result<List<Location>>> all() => guard(
    () async => parseList(await _api.get('locations'), Location.fromJson),
  );

  /// Скільки інструментів зараз лежить на кожній локації (id → кількість).
  /// Інструменти на руках у працівників сюди не входять.
  Future<Result<Map<String, int>>> toolCounts() => guard(() async {
    final counts = <String, int>{};
    for (final entry in await _api.get('tools/placements') as List<Object?>) {
      final locationId = (entry! as Map<String, Object?>)['locationId'];
      if (locationId is String) {
        counts[locationId] = (counts[locationId] ?? 0) + 1;
      }
    }
    return counts;
  });
}
