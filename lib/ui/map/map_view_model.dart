import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/transfer_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/device_services.dart';
import '../../data/services/geocoding_service.dart';
import '../../utils/geo.dart';
import '../../utils/result.dart';
import '../../utils/sorting.dart';

export '../../utils/geo.dart' show GeoPoint, distanceMeters;

/// Локація компанії разом з відстанню від користувача (якщо місце відоме).
class LocationItem {
  const LocationItem({
    required this.location,
    this.distanceMeters,
    this.toolCount = 0,
  });

  final Location location;
  final double? distanceMeters;

  /// Скільки інструментів зараз лежить на локації.
  final int toolCount;
}

class MapViewModel extends ChangeNotifier {
  MapViewModel({
    required this._auth,
    required this._locations,
    required this._users,
    required this._geolocation,
    required this._geocoding,
  });

  /// Центр карти, доки невідомо ні місця користувача, ні локацій (Київ).
  static const fallbackCenter = (latitude: 50.4501, longitude: 30.5234);

  final AuthRepository _auth;
  final LocationRepository _locations;
  final UserRepository _users;
  final GeolocationService _geolocation;
  final GeocodingService _geocoding;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  List<Location> _all = const [];
  Map<String, int> _toolCounts = const {};

  /// Колеги, чиє місце відоме серверу; лише для адміністрації, працівник їх не бачить.
  List<AppUser> coworkers = const [];

  GeoPoint? _myPosition;
  GeoPoint? get myPosition => _myPosition;

  /// Чому не видно власного місця; `null` — місце відоме або ще визначається.
  String? positionNotice;

  String _query = '';
  String get query => _query;

  Location? _selected;
  Location? get selected => _selected;

  /// Місце, знайдене за адресою й показане на карті.
  Place? _place;
  Place? get place => _place;

  bool _searchingAddress = false;
  bool get searchingAddress => _searchingAddress;

  bool _disposed = false;

  /// Локації, що відповідають пошуку, — від найближчої до найдальшої.
  List<LocationItem> get items {
    final needle = _query.trim().toLowerCase();
    final me = _myPosition;
    final result = [
      for (final location in _all)
        if (needle.isEmpty ||
            location.name.toLowerCase().contains(needle) ||
            (location.address?.toLowerCase().contains(needle) ?? false))
          LocationItem(
            location: location,
            toolCount: _toolCounts[location.id] ?? 0,
            distanceMeters: me == null
                ? null
                : distanceMeters(me, (
                    latitude: location.latitude,
                    longitude: location.longitude,
                  )),
          ),
    ];
    if (me == null) {
      result.sort((a, b) => compareNames(a.location.name, b.location.name));
    } else {
      result.sort((a, b) => a.distanceMeters!.compareTo(b.distanceMeters!));
    }
    return result;
  }

  bool get hasLocations => _all.isNotEmpty;

  /// Куди навести карту при відкритті: власне місце, інакше перша локація.
  GeoPoint get initialCenter {
    if (_myPosition case final me?) return me;
    if (_all.isNotEmpty) {
      return (latitude: _all.first.latitude, longitude: _all.first.longitude);
    }
    return fallbackCenter;
  }

  Future<void> load() async {
    _loading = true;
    _notify();
    await reload();
    await locate();
  }

  /// Перечитує дані, не чіпаючи власне місце.
  Future<void> reload() async {
    final (locations, users, counts) = await (
      _locations.all(),
      _users.all(),
      _locations.toolCounts(),
    ).wait;
    switch (locations) {
      case Ok(:final value):
        // Неактивні локації працівнику не потрібні.
        _all = [
          for (final l in value)
            if (l.isActive) l,
        ];
        _error = null;
      case Err(:final message):
        _error = message;
    }
    // Кількість інструментів і колеги — доповнення: без них карта так само корисна.
    _toolCounts = switch (counts) {
      Ok(:final value) => value,
      Err() => const {},
    };
    final me = _auth.user?.id;
    final manager = _auth.user?.isManager ?? false;
    coworkers = switch (users) {
      Ok(:final value) when manager => [
        for (final u in value)
          if (u.id != me && u.isActive && u.latitude != null) u,
      ],
      _ => const [],
    };
    _loading = false;
    _notify();
  }

  /// Визначає власне місце. Відмова в дозволі карту не ламає —
  /// лише пояснюємо, чому немає позначки й відстаней.
  Future<void> locate() async {
    final reading = await _geolocation.current();
    final latitude = reading.latitude;
    final longitude = reading.longitude;
    if (latitude != null && longitude != null) {
      _myPosition = (latitude: latitude, longitude: longitude);
      positionNotice = null;
    } else {
      positionNotice = switch (reading.failure) {
        LocationFailure.serviceDisabled => S.locationServiceOff,
        LocationFailure.permissionDenied => S.locationDenied,
        _ => S.locationUnavailable,
      };
    }
    _notify();
  }

  void search(String value) {
    _query = value;
    _notify();
  }

  void select(Location? location) {
    _selected = location;
    _notify();
  }

  /// Шукає введений текст як адресу: спершу поблизу користувача.
  Future<Result<List<Place>>> searchAddress() async {
    _searchingAddress = true;
    _notify();
    final near = initialCenter;
    final result = await _geocoding.search(
      _query.trim(),
      latitude: near.latitude,
      longitude: near.longitude,
    );
    _searchingAddress = false;
    _notify();
    return result;
  }

  /// Показує знайдене місце; фільтр локацій скидається, щоб вони не зникли.
  void showPlace(Place? place) {
    _place = place;
    if (place != null) {
      _query = '';
      _selected = null;
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
