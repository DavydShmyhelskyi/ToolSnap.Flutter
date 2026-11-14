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
}
