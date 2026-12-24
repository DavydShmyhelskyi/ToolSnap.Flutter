import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/vehicle_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/form_draft_store.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../../utils/result.dart';
import 'vehicles_view_model.dart';
import '../core/widgets.dart';

class FuelLogViewModel extends ChangeNotifier {
  FuelLogViewModel({
    required this._auth,
    required this._vehicles,
    required this._picker,
    required this.vehicleId,
  });

  final AuthRepository _auth;
  final VehicleRepository _vehicles;
  final PhotoPickerService _picker;
  final String vehicleId;

  FuelKind kind = FuelKind.diesel;

  /// Чернетка: чек і поля переживають блокування й закриття застосунку.
  late final FormDraft draft;

  PickedPhoto? get receipt => draft.photos.firstOrNull?.photo;
  bool busy = false;
  String? error;

  bool _disposed = false;

  /// Камера відповідає й тоді, коли екран уже закрило блокування.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void setKind(FuelKind? value) {
    if (value == null) return;
    kind = value;
    notifyListeners();
  }

  Future<void> pickReceipt({required bool fromCamera}) async {
    draft.expectPhoto('receipt', single: true);
    try {
      final photo = fromCamera
          ? await _picker.fromCamera()
          : (await _picker.fromGallery()).firstOrNull;
      if (photo != null) {
        draft.setPhotos([(slot: 'receipt', photo: photo)]);
        error = null;
      }
    } on Exception catch (e) {
      error = photoError(e);
    }
    notifyListeners();
  }

  /// Число з поля вводу; кому теж приймаємо як десятковий роздільник.
  static num? parseNumber(String text) =>
      num.tryParse(text.trim().replaceAll(',', '.'));

  /// Повертає `true`, якщо запис створено.
  Future<bool> submit({
    required num liters,
    required num amount,
    int? usage,
    String? note,
  }) async {
    final userId = _auth.user?.id;
    final photo = receipt;
    if (userId == null) return false;
    if (photo == null) {
      error = S.fuelReceiptRequired;
      notifyListeners();
      return false;
    }

    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    final result = await _vehicles.addFuelLog(
      vehicleId: vehicleId,
      userId: userId,
      kind: kind,
      liters: liters,
      amount: amount,
      usage: usage,
      note: note,
      receipt: photo,
      saved: draft.finish,
    );
    busy = false;
    if (result case Err(:final message)) {
      error = message;
      draft.reopen();
    }
    notifyListeners();
    return result is Ok;
  }
}

/// Запис про заправку з обов'язковим фото чека.
/// Запис чекає підтвердження адміністратора.
class FuelLogScreen extends StatefulWidget {
  const FuelLogScreen({super.key, required this.item});

  final MyVehicleItem item;

  @override
  State<FuelLogScreen> createState() => _FuelLogScreenState();
}

class _FuelLogScreenState extends State<FuelLogScreen> {
  late final FuelLogViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  final _liters = TextEditingController();
  final _amount = TextEditingController();
  final _usage = TextEditingController();
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _auth;
    _viewModel = FuelLogViewModel(
      auth: context.read(),
      vehicles: context.read(),
      picker: context.read(),
      vehicleId: widget.item.vehicle.id,
    );
    _draft = _viewModel.draft = context.read<FormDraftStore>().open(
      'fuel:${widget.item.vehicle.id}',
      route: Routes.vehicles,
      fields: () => {
        'kind': _viewModel.kind.name,
        for (final (name, field) in _named) name: field.text,
      },
    );
    if (_draft.restored case final saved?) {
      _viewModel.kind = FuelKind.values.byName(saved['kind']! as String);
      for (final (name, field) in _named) {
        field.text = saved[name]! as String;
      }
    }
    _draft
      ..onRecovered = _viewModel.notifyListeners
      ..ready();
  }

  late final AuthRepository _auth = context.read();
  late final FormDraft _draft;

  List<(String, TextEditingController)> get _named => [
    ('liters', _liters),
    ('amount', _amount),
    ('usage', _usage),
    ('note', _note),
  ];

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _viewModel.dispose();
    _liters.dispose();
    _amount.dispose();
    _usage.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _positive(String? value) {
    final number = FuelLogViewModel.parseNumber(value ?? '');
    return number == null || number <= 0 ? S.fuelNumberRequired : null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final saved = await _viewModel.submit(
      liters: FuelLogViewModel.parseNumber(_liters.text)!,
      amount: FuelLogViewModel.parseNumber(_amount.text)!,
      usage: int.tryParse(_usage.text.trim()),
      note: _note.text.trim(),
    );
    // Екран могли закрити, поки чекали: тоді закривати вже нема чого.
    if (!saved || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(S.fuelSaved)));
    router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(S.fuelAdd)),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final vm = _viewModel;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${widget.item.title} · ${widget.item.plate}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<FuelKind>(
                  initialValue: vm.kind,
                  decoration: InputDecoration(
                    label: FieldLabel(S.fuelKindLabel),
                  ),
                  items: [
                    for (final kind in FuelKind.values)
                      DropdownMenuItem(
                        value: kind,
                        child: Text(S.fuelKind(kind)),
                      ),
                  ],
                  onChanged: vm.setKind,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _liters,
                  keyboardType: decimal,
                  decoration: InputDecoration(label: FieldLabel(S.fuelLiters)),
                  validator: _positive,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amount,
                  keyboardType: decimal,
                  decoration: InputDecoration(label: FieldLabel(S.fuelAmount)),
                  validator: _positive,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usage,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(label: FieldLabel(S.fuelUsage)),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? null
                      : int.tryParse(value.trim()) == null
                      ? S.fuelUsageInvalid
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _note,
                  decoration: InputDecoration(label: FieldLabel(S.note)),
                  maxLines: 2,
                  // Довшу сервер не прийме.
                  maxLength: 1000,
                ),
                const SizedBox(height: 16),
                Text(S.fuelReceipt, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                if (vm.receipt case final receipt?) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      receipt.bytes,
                      height: 160,
                      fit: BoxFit.cover,
                      cacheHeight: decodeWidth(context, 160),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: vm.busy
                            ? null
                            : () => vm.pickReceipt(fromCamera: true),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(S.camera),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: vm.busy
                            ? null
                            : () => vm.pickReceipt(fromCamera: false),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(S.gallery),
                      ),
                    ),
                  ],
                ),
                if (vm.error case final error?) ...[
                  const SizedBox(height: 12),
                  Text(error, style: TextStyle(color: theme.colorScheme.error)),
                  if (needsAppSettings(error)) const OpenSettingsButton(),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: vm.busy ? null : _submit,
                  child: Text(S.fuelSubmit),
                ),
                const SizedBox(height: 8),
                Text(
                  S.fuelApprovalNote,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
