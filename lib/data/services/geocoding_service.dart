import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../../config/strings.dart';
import '../../utils/result.dart';

/// Місце, знайдене за адресою.
class Place {
  const Place({
    required this.label,
    required this.latitude,
    required this.longitude,
  });

  final String label;
  final double latitude;
  final double longitude;
}

/// Пошук за адресою через Nominatim (OpenStreetMap) — без ключа й оплати.
/// Правила сервісу вимагають називати застосунок і не шукати на кожну літеру,
/// тому викликати лише за явною дією користувача.
class GeocodingService {
  GeocodingService({http.Client? client}) : _http = client ?? http.Client();

  final http.Client _http;

  /// До п'яти місць за запитом [query]; поблизу вказаної точки — першими.
  Future<Result<List<Place>>> search(
    String query, {
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'json',
      'q': query,
      'limit': '5',
      'viewbox':
          '${longitude - 0.5},${latitude + 0.5},'
          '${longitude + 0.5},${latitude - 0.5}',
    });
    try {
      final response = await _http
          .get(
            uri,
            headers: const {
              'User-Agent': AppConfig.applicationId,
              'Accept-Language': 'uk',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return const Err(S.mapAddressFailed);
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as List<Object?>;
      return Ok([
        for (final item in json.cast<Map<String, Object?>>())
          Place(
            label: item['display_name']! as String,
            latitude: double.parse(item['lat']! as String),
            longitude: double.parse(item['lon']! as String),
          ),
      ]);
    } on FormatException {
      return const Err(S.mapAddressFailed);
    } on Exception {
      return const Err(S.noConnection);
    }
  }
}
