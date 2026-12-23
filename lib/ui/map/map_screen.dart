import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/app_config.dart';
import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/services/geocoding_service.dart';
import '../../utils/result.dart';
import '../core/app_drawer.dart';
import '../core/reload_on_sync.dart';
import '../core/notification_bell.dart';
import '../core/widgets.dart';
import 'map_view_model.dart';

/// Джерело плиток карти. У тестах підміняється порожнім, щоб не ходити в мережу.
class MapTileSource {
  const MapTileSource(this.urlTemplate);

  /// Плитки OpenStreetMap — безкоштовні й без ключа.
  static const openStreetMap = MapTileSource(
    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );

  final String? urlTemplate;
}

/// Карта локацій компанії з власним місцем і відстанями.
/// На широкому екрані список локацій стоїть поруч із картою,
/// на вузькому — відкривається знизу.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _wideLayout = 720.0;

  late final MapViewModel _viewModel;
  final _mapController = MapController();
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = MapViewModel(
      auth: context.read(),
      locations: context.read(),
      users: context.read(),
      geolocation: context.read(),
      geocoding: context.read(),
    );
    // Спершу присвоюємо поле: load() сповіщає слухачів одразу.
    _viewModel
      ..addListener(_centerOnMeOnce)
      ..load();
  }

  bool _centeredOnMe = false;

  /// Місце користувача стає відомим уже після показу карти — тоді один раз
  /// наводимо на нього, якщо користувач ще нічого не обрав сам.
  void _centerOnMeOnce() {
    final me = _viewModel.myPosition;
    // Поки триває завантаження або сталася помилка, карти на екрані немає.
    if (_centeredOnMe ||
        me == null ||
        _viewModel.loading ||
        _viewModel.error != null) {
      return;
    }
    _centeredOnMe = true;
    if (_viewModel.selected != null || _viewModel.place != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _mapController.move(LatLng(me.latitude, me.longitude), 14);
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _mapController.dispose();
    _search.dispose();
    super.dispose();
  }

  void _focus(Location location) {
    _viewModel.select(location);
    _mapController.move(LatLng(location.latitude, location.longitude), 16);
  }

  /// Наводить карту на власне місце або пояснює, чому воно невідоме.
  Future<void> _goToMe() async {
    final messenger = ScaffoldMessenger.of(context);
    if (_viewModel.myPosition == null) await _viewModel.locate();
    final me = _viewModel.myPosition;
    if (me != null) {
      _mapController.move(LatLng(me.latitude, me.longitude), 16);
    } else if (_viewModel.positionNotice case final notice?) {
      messenger.showSnackBar(SnackBar(content: Text(notice)));
    }
  }

  /// Шукає введений текст як адресу й наводить карту на вибране місце.
  Future<void> _searchAddress() async {
    if (_viewModel.query.trim().isEmpty || _viewModel.searchingAddress) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final result = await _viewModel.searchAddress();
    if (!mounted) return;
    final List<Place> places;
    switch (result) {
      case Ok(:final value) when value.isNotEmpty:
        places = value;
      case Ok():
        messenger.showSnackBar(SnackBar(content: Text(S.mapAddressNotFound)));
        return;
      case Err(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
        return;
    }
    final picked = await showModalBottomSheet<Place>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final place in places)
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(place.label),
              onTap: () => Navigator.pop(context, place),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    _search.clear();
    _viewModel.showPlace(picked);
    _mapController.move(LatLng(picked.latitude, picked.longitude), 17);
  }

  Future<void> _openList() async {
    final picked = await showModalBottomSheet<Location>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _LocationList(
          items: _viewModel.items,
          selected: _viewModel.selected,
          onTap: (location) => Navigator.pop(context, location),
        ),
      ),
    );
    if (picked != null) _focus(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(S.menuMap),
        actions: const [NotificationBell()],
      ),
      drawer: const AppDrawer(),
      body: ReloadOnSync(
        onChanged: _viewModel.reload,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final vm = _viewModel;
            if (vm.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (vm.error != null) {
              return AsyncBody(
                loading: false,
                error: vm.error,
                onRefresh: vm.load,
                child: const SizedBox.shrink(),
              );
            }

            final searchField = Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: vm.search,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchAddress(),
                decoration: InputDecoration(
                  hintText: S.mapSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  suffixIcon: vm.query.isEmpty
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: S.mapSearchAddress,
                              icon: vm.searchingAddress
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.travel_explore),
                              onPressed: _searchAddress,
                            ),
                            IconButton(
                              tooltip: S.mapClearSearch,
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _search.clear();
                                vm.search('');
                              },
                            ),
                          ],
                        ),
                ),
              ),
            );

            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= _wideLayout;
                final map = _buildMap(context, showListButton: !wide);
                if (!wide) {
                  return Column(
                    children: [
                      searchField,
                      Expanded(child: map),
                    ],
                  );
                }
                return Row(
                  children: [
                    SizedBox(
                      width: 340,
                      child: Column(
                        children: [
                          searchField,
                          Expanded(
                            child: _LocationList(
                              items: vm.items,
                              selected: vm.selected,
                              onTap: _focus,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: map),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMap(BuildContext context, {required bool showListButton}) {
    final vm = _viewModel;
    final colors = Theme.of(context).colorScheme;
    final center = vm.initialCenter;
    final tiles = context.read<MapTileSource>().urlTemplate;
    final selected = vm.selected;
    final me = vm.myPosition;
    final place = selected == null ? vm.place : null;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(center.latitude, center.longitude),
            initialZoom: 13,
            backgroundColor: colors.surfaceContainerHighest,
            onTap: (_, _) => vm.select(null),
          ),
          children: [
            if (tiles != null)
              TileLayer(
                urlTemplate: tiles,
                // OpenStreetMap вимагає, щоб застосунок себе називав.
                userAgentPackageName: AppConfig.applicationId,
                // Типово бібліотека тримала б на телефоні до 1 ГБ плиток.
                tileProvider: NetworkTileProvider(
                  cachingProvider:
                      BuiltInMapCachingProvider.getOrCreateInstance(
                        maxCacheSize: 50 * 1000 * 1000,
                      ),
                ),
                // У темній темі плитки перефарбовуються: світла карта засліплювала б.
                tileBuilder: Theme.of(context).brightness == Brightness.dark
                    ? darkModeTileBuilder
                    : null,
              ),
            MarkerLayer(
              markers: [
                for (final user in vm.coworkers)
                  Marker(
                    point: LatLng(user.latitude!, user.longitude!),
                    width: 36,
                    height: 36,
                    child: Tooltip(
                      message: user.fullName,
                      child: Icon(Icons.person_pin, color: colors.tertiary),
                    ),
                  ),
                for (final item in vm.items)
                  Marker(
                    point: LatLng(
                      item.location.latitude,
                      item.location.longitude,
                    ),
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: IconButton(
                      key: ValueKey('location-${item.location.id}'),
                      tooltip: item.location.name,
                      padding: EdgeInsets.zero,
                      onPressed: () => _focus(item.location),
                      icon: Icon(
                        Icons.location_on,
                        size: 40,
                        color: item.location.id == selected?.id
                            ? colors.primary
                            : colors.error,
                      ),
                    ),
                  ),
                if (vm.place case final found?)
                  Marker(
                    key: const ValueKey('found-place'),
                    point: LatLng(found.latitude, found.longitude),
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: Tooltip(
                      message: found.label,
                      child: Icon(
                        Icons.place,
                        size: 44,
                        color: colors.secondary,
                      ),
                    ),
                  ),
                if (me != null)
                  Marker(
                    point: LatLng(me.latitude, me.longitude),
                    width: 28,
                    height: 28,
                    child: Tooltip(
                      message: S.mapMyPosition,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.onPrimary, width: 3),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (tiles != null)
              SimpleAttributionWidget(
                source: const Text('OpenStreetMap contributors'),
                // Без цього фон завжди світлий: бібліотека не бачить нашої теми.
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
          ],
        ),
        // Пояснення замість мовчазної порожньої карти.
        if (!vm.hasLocations || vm.items.isEmpty || vm.positionNotice != null)
          Align(
            alignment: Alignment.topCenter,
            child: Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  !vm.hasLocations
                      ? S.mapNoLocations
                      : vm.items.isEmpty
                      ? S.mapNoLocationMatch
                      : vm.positionNotice!,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        // Кнопки над карткою, хоч би скільки рядків у ній було.
        Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                alignment: Alignment.centerRight,
                padding: EdgeInsets.only(
                  right: 12,
                  // Вище за підпис авторства карти внизу.
                  bottom: selected == null && place == null ? 56 : 0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showListButton)
                      FloatingActionButton.small(
                        heroTag: 'map-list',
                        tooltip: S.mapList,
                        onPressed: _openList,
                        child: const Icon(Icons.list),
                      ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'map-me',
                      tooltip: S.mapMyPosition,
                      onPressed: _goToMe,
                      child: const Icon(Icons.my_location),
                    ),
                  ],
                ),
              ),
              if (selected != null)
                _SelectedCard(
                  item: vm.items.firstWhere(
                    (i) => i.location.id == selected.id,
                    orElse: () => LocationItem(location: selected),
                  ),
                  onClose: () => vm.select(null),
                ),
              if (place != null)
                Card(
                  margin: const EdgeInsets.all(12),
                  child: ListTile(
                    title: Text(place.label),
                    subtitle: me == null
                        ? null
                        : Text(
                            S.mapDistance(
                              formatDistance(
                                distanceMeters(me, (
                                  latitude: place.latitude,
                                  longitude: place.longitude,
                                )),
                              ),
                            ),
                          ),
                    trailing: IconButton(
                      tooltip: S.mapCloseCard,
                      icon: const Icon(Icons.close),
                      onPressed: () => vm.showPlace(null),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Відстань для показу: «120 м» або «3.4 км».
String formatDistance(double meters) => meters < 1000
    ? S.metersText('${meters.round()}')
    : S.kilometersText((meters / 1000).toStringAsFixed(1));

class _LocationList extends StatelessWidget {
  const _LocationList({
    required this.items,
    required this.selected,
    required this.onTap,
  });

  final List<LocationItem> items;
  final Location? selected;
  final ValueChanged<Location> onTap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return EmptyListMessage(S.mapNothingFound);
    return ListView(
      shrinkWrap: true,
      children: [
        for (final item in items)
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(item.location.name),
            subtitle: switch (item.location.address) {
              final address? when address.isNotEmpty => Text(address),
              _ => null,
            },
            trailing: switch (item.distanceMeters) {
              final distance? => Text(formatDistance(distance)),
              null => null,
            },
            selected: item.location.id == selected?.id,
            onTap: () => onTap(item.location),
          ),
      ],
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.item, required this.onClose});

  final LocationItem item;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final address = item.location.address;
    final distance = item.distanceMeters;

    return Card(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        title: Text(item.location.name, style: theme.textTheme.titleMedium),
        subtitle: Text(
          [
            if (address != null && address.isNotEmpty) address,
            if (item.toolCount > 0) S.mapToolsHere(item.toolCount),
            if (distance != null) S.mapDistance(formatDistance(distance)),
            // Сервер приймає «взяти / повернути» лише в радіусі 50 м.
            if (distance != null && distance <= 50) S.mapWithinRange,
          ].join('\n'),
        ),
        trailing: IconButton(
          tooltip: S.mapCloseCard,
          icon: const Icon(Icons.close),
          onPressed: onClose,
        ),
      ),
    );
  }
}
