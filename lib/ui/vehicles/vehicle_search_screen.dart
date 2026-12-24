import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/damage_repository.dart';
import '../damage/report_screen.dart';
import '../../data/models/evidence.dart';
import '../core/search_picker.dart';
import '../core/evidence.dart';
import '../core/home_back_scope.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/vehicle_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/widgets.dart';
import 'vehicles_view_model.dart';

/// Результат пошуку з підписом і фото.
class VehicleSearchItem {
  VehicleSearchItem({
    required this.card,
    required this.title,
    this.counter = true,
  });

  /// Є пробіг чи мотогодини.
  final bool counter;

  final VehicleCard card;
  final String title;
  Uint8List? photo;
}

class VehicleSearchViewModel extends ChangeNotifier {
  VehicleSearchViewModel({
    required this._auth,
    required this._vehicles,
    required this._locations,
    required this._geolocation,
  });

  /// Коротший запит дав би надто багато збігів.
  static const minQueryLength = 2;

  final AuthRepository _auth;
  final VehicleRepository _vehicles;
  final LocationRepository _locations;
  final GeolocationService _geolocation;

  bool searching = false;
  String? error;

  /// `null` — пошук ще не виконувався.
  List<VehicleSearchItem>? results;

  // Номер останнього запиту: відповідь на застарілий запит ігноруємо.
  int _generation = 0;
  bool _disposed = false;

  Future<void> search(String query) async {
    final plate = query.trim();
    final generation = ++_generation;
    if (plate.length < minQueryLength) {
      results = null;
      error = null;
      _notify();
      return;
    }
    searching = true;
    _notify();

    final (catalog, found) = await (
      _vehicles.catalog(),
      _vehicles.search(plate),
    ).wait;
    if (generation != _generation) return;

    searching = false;
    switch ((catalog, found)) {
      case (Ok(value: final catalog), Ok(value: final cards)):
        results = [
          for (final card in cards)
            VehicleSearchItem(
              card: card,
              title: catalog.title(card.modelId),
              counter: catalog.hasCounter(card.modelId),
            ),
        ];
        error = null;
      case (Err(:final message), _) || (_, Err(:final message)):
        error = message;
    }
    _notify();

    await Future.wait([
      for (final item in results ?? const <VehicleSearchItem>[])
        _vehicles.photo(item.card.photoId).then((photo) {
          if (photo == null || generation != _generation) return;
          item.photo = photo;
          _notify();
        }),
    ]);
  }

  Future<Result<LocationChoice>> locationChoice() =>
      loadLocationChoice(_locations, _geolocation);

  Future<Result<void>> take(
    VehicleSearchItem item,
    Location location,
    DateTime? dueAt,
    Evidence evidence,
  ) async {
    final userId = _auth.user?.id;
    if (userId == null) return Err(S.requestFailed);
    return _vehicles.take(
      vehicleId: item.card.id,
      userId: userId,
      locationId: location.id,
      dueAt: dueAt,
      evidence: evidence,
    );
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

/// Пошук транспорту за фрагментом номера й вибір за фото.
/// Закривається з результатом `true`, якщо транспорт узято.
class VehicleSearchScreen extends StatefulWidget {
  const VehicleSearchScreen({super.key});

  @override
  State<VehicleSearchScreen> createState() => _VehicleSearchScreenState();
}

class _VehicleSearchScreenState extends State<VehicleSearchScreen> {
  late final VehicleSearchViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VehicleSearchViewModel(
      auth: context.read(),
      vehicles: context.read(),
      locations: context.read(),
      geolocation: context.read(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  bool _opening = false;

  /// Місце шукаємо кілька секунд: другий дотик не повинен відкрити друге вікно.
  Future<void> _take(VehicleSearchItem item) async {
    if (_opening) return;
    _opening = true;
    try {
      await _open(item);
    } finally {
      _opening = false;
    }
  }

  Future<void> _open(VehicleSearchItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final choice = await _viewModel.locationChoice();
    if (!mounted) return;
    switch (choice) {
      case Err(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
      case Ok(:final value):
        final taken = await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (context) =>
              _TakeSheet(item: item, choice: value, viewModel: _viewModel),
        );
        if (taken ?? false) {
          messenger.showSnackBar(SnackBar(content: Text(S.vehicleTaken)));
          // Після PIN екран може стояти в стеку сам.
          router.canPop() ? router.pop(true) : router.go(Routes.vehicles);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: ScreenTitle(S.vehicleTake),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              onChanged: _viewModel.search,
              decoration: InputDecoration(
                label: FieldLabel(S.plateSearch),
                hintText: S.plateSearchHint,
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                final vm = _viewModel;
                final results = vm.results;
                if (vm.searching) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Прокручується: з відкритою клавіатурою місця лишається обмаль.
                Widget message(String text) =>
                    ListView(children: [EmptyListMessage(text)]);
                if (vm.error case final error?) return message(error);
                if (results == null) return message(S.plateSearchStart);
                if (results.isEmpty) return message(S.plateSearchEmpty);
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final item in results)
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: ToolThumbnail(photo: item.photo),
                          title: Text(item.card.plateNumber ?? S.noPlate),
                          subtitle: Text(
                            [
                              item.title,
                              ?switch (item.card.mark) {
                                VehicleMark.repair => S.vehicleInRepair,
                                VehicleMark.service => S.vehicleInService,
                                VehicleMark.writtenOff => S.vehicleWrittenOff,
                                null => null,
                              },
                            ].join('\n'),
                          ),
                          enabled: item.card.mark != VehicleMark.writtenOff,
                          trailing: item.card.mark == VehicleMark.writtenOff
                              ? const Icon(Icons.block)
                              : const Icon(Icons.chevron_right),
                          onTap: () => _take(item),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Підтвердження взяття: локація (найближча за замовчуванням) і термін.
class _TakeSheet extends StatefulWidget {
  const _TakeSheet({
    required this.item,
    required this.choice,
    required this.viewModel,
  });

  final VehicleSearchItem item;
  final LocationChoice choice;
  final VehicleSearchViewModel viewModel;

  @override
  State<_TakeSheet> createState() => _TakeSheetState();
}

class _TakeSheetState extends State<_TakeSheet> {
  late Location? _location = widget.choice.nearest;
  bool _hasDeadline = false;
  DateTime _deadline = DateTime.now().add(const Duration(days: 1));
  bool _busy = false;
  String? _error;

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time == null) return;
    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  bool _confirming = false;

  /// Другий дотик, поки перший чекає на вікно чи мережу, не повинен узяти двічі.
  Future<void> _confirm() async {
    if (_confirming) return;
    _confirming = true;
    try {
      await _take();
    } finally {
      _confirming = false;
    }
  }

  Future<void> _take() async {
    final location = _location;
    if (location == null) return;
    if (!await confirmDamaged(context, vehicleId: widget.item.card.id)) return;
    if (!mounted) return;
    final counter = widget.item.counter;
    final setup = context.read<DamageRepository>().vehiclePhotos(
      widget.item.card.id,
    );
    final evidence = await showEvidenceDialog(
      context,
      draftKey: 'take:${widget.item.card.id}',
      route: Routes.vehicleSearch,
      slots: vehicleSlots(counter: counter, sides: setup.sides),
      outlines: setup.outlines,
      askUsage: counter,
      report: DamageTarget(
        title: widget.item.title,
        stage: 'take',
        vehicleId: widget.item.card.id,
      ),
    );
    if (evidence == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await widget.viewModel.take(
      widget.item,
      location,
      _hasDeadline ? _deadline : null,
      evidence,
    );
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.pop(context, true);
      case Err(:final message):
        setState(() {
          _busy = false;
          _error = message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final locations = widget.choice.locations;

    return SingleChildScrollView(
      // Підіймаємо вміст над клавіатурою.
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ToolThumbnail(photo: item.photo),
            title: Text(item.card.plateNumber ?? S.noPlate),
            subtitle: Text(item.title),
          ),
          const SizedBox(height: 8),
          if (locations.isEmpty)
            Text(S.mapNoLocations)
          else
            SearchPickerField<Location>(
              label: S.vehicleTakeWhere,
              value: _location,
              options: locations,
              title: (location) => location.name,
              onChanged: (value) => setState(() => _location = value),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(S.setDeadline),
            value: _hasDeadline,
            onChanged: (value) => setState(() => _hasDeadline = value),
          ),
          if (_hasDeadline)
            OutlinedButton.icon(
              onPressed: _pickDeadline,
              icon: const Icon(Icons.event),
              label: Text(formatDateTime(_deadline)),
            ),
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy || _location == null ? null : _confirm,
            child: Text(S.vehicleTakeConfirm),
          ),
        ],
      ),
    );
  }
}
