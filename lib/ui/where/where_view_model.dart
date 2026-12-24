import 'package:flutter/foundation.dart';

import '../../config/strings.dart';
import '../../data/models/tool_models.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/sync/local_store.dart';
import '../../data/sync/sections.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../../utils/sorting.dart';

/// Де інструмент зараз. Позначка адміністратора важливіша за видачу — як і в панелі.
enum ToolPlaceState { free, held, rented, service, lost, writtenOff }

/// Інструмент компанії й усе, що відомо про його місце.
class ToolPlace {
  const ToolPlace({
    required this.tool,
    required this.title,
    required this.subtitle,
    required this.state,
    this.holder,
    this.holderId,
    this.location,
    this.freeAt,
  });

  final Tool tool;

  /// Кличка або тип: «Перфоратор».
  final String title;

  /// Бренд і модель.
  final String subtitle;
  final ToolPlaceState state;

  /// Хто тримає або хто орендує; клієнта бачить лише адміністрація.
  final String? holder;
  final String? holderId;

  /// Об'єкт, де інструмент видано чи лежить.
  final String? location;

  /// Коли має звільнитися; `null` — термін не вказано.
  final DateTime? freeAt;

  bool get overdue => freeAt?.isBefore(DateTime.now().toUtc()) ?? false;

  bool get busy =>
      state == ToolPlaceState.held || state == ToolPlaceState.rented;

  bool matches(String needle) =>
      '$title $subtitle ${tool.serialNumber ?? ''} ${holder ?? ''} ${location ?? ''}'
          .toLowerCase()
          .contains(needle);
}

/// «Де інструмент»: усе з копії на телефоні, тож працює й без зв'язку. Показує людину й
/// об'єкт, але не координати: їх працівники не бачать.
class WhereViewModel extends ChangeNotifier {
  WhereViewModel({required this._store, required this._catalog});

  final LocalStore _store;
  final CatalogRepository _catalog;

  bool _loading = true;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  List<ToolPlace> _all = const [];
  String _query = '';
  bool _disposed = false;

  List<ToolPlace> get items {
    final needle = _query.trim().toLowerCase();
    return needle.isEmpty
        ? _all
        : [
            for (final item in _all)
              if (item.matches(needle)) item,
          ];
  }

  ToolPlace? byId(String toolId) {
    for (final item in _all) {
      if (item.tool.id == toolId) return item;
    }
    return null;
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  Future<void> load() async {
    switch (await _catalog.load()) {
      case Ok(value: final catalog):
        _all = _places(catalog);
        _error = null;
      case Err(:final message):
        _error = message;
    }
    _loading = false;
    if (!_disposed) notifyListeners();
  }

  List<ToolPlace> _places(Catalog catalog) {
    Map<Object?, String> names(String section, String field) => {
      for (final r in _store.section(section)) r['id']: r[field] as String,
    };
    final users = names(Sections.users, 'fullName');
    final locations = names(Sections.locations, 'name');
    final rented = <Object?, (String?, DateTime?)>{
      for (final rental in _store.section(Sections.rentals))
        for (final item
            in (rental['items'] as List<Object?>? ?? const [])
                .cast<Map<String, Object?>>())
          if (item['handedOverAt'] != null && item['returnedAt'] == null)
            item['toolId']: (
              rental['renterName'] as String?,
              parseUtcOrNull(rental['dueAt']),
            ),
    };

    final places = [
      for (final r in _store.section(Sections.tools))
        _place(r, catalog, users, locations, rented[r['id']]),
    ];
    return places..sort((a, b) {
      final byTitle = compareNames(a.title, b.title);
      return byTitle != 0
          ? byTitle
          : (a.tool.serialNumber ?? '').compareTo(b.tool.serialNumber ?? '');
    });
  }

  ToolPlace _place(
    Map<String, Object?> r,
    Catalog catalog,
    Map<Object?, String> users,
    Map<Object?, String> locations,
    (String?, DateTime?)? rental,
  ) {
    final tool = Tool.fromJson(r);
    final holderId = r['holderId'] as String?;
    final state = switch (r['mark']) {
      'service' => ToolPlaceState.service,
      'lost' => ToolPlaceState.lost,
      'written_off' => ToolPlaceState.writtenOff,
      _ when holderId != null => ToolPlaceState.held,
      _ when rental != null => ToolPlaceState.rented,
      _ => ToolPlaceState.free,
    };
    final held = state == ToolPlaceState.held;
    final isRented = state == ToolPlaceState.rented;
    return ToolPlace(
      tool: tool,
      title: tool.nickname ?? catalog.typeTitle(tool),
      subtitle: catalog.brandAndModel(tool),
      state: state,
      holderId: held ? holderId : null,
      holder: held
          ? users[holderId] ?? S.unknownUser
          : isRented
          ? rental?.$1
          : null,
      location: switch (state) {
        ToolPlaceState.held => locations[r['takenLocationId']],
        ToolPlaceState.free => locations[r['locationId']],
        _ => null,
      },
      freeAt: held
          ? parseUtcOrNull(r['dueAt'])
          : isRented
          ? rental?.$2
          : null,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
