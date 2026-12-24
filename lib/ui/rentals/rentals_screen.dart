import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/damage_models.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/work_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/form_draft_store.dart';
import '../../data/repositories/rental_repository.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import '../core/reload_on_sync.dart';
import '../core/widgets.dart';

/// «Оренда»: видати клієнту й прийняти назад інструмент із фото стану.
class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key});

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  bool _loading = true;
  String? _error;
  List<Rental> _rentals = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await context.read<RentalRepository>().rentals();
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (result) {
        case Ok(:final value):
          _rentals = value;
          _error = null;
        case Err(:final message):
          _error = message;
      }
    });
  }

  Future<void> _act(RentalItem item, {required bool handover}) async {
    final outcome = await showModalBottomSheet<_Outcome>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ItemSheet(item: item, handover: handover),
    );
    if (outcome == null || !mounted) return;
    final repository = context.read<RentalRepository>();
    final result = handover
        ? await repository.handOver(
            item,
            outcome.photo,
            saved: outcome.saved,
            refused: outcome.refused,
          )
        : await repository.returnItem(
            item,
            damaged: outcome.damaged,
            damageNote: outcome.note,
            photo: outcome.photo,
            saved: outcome.saved,
            refused: outcome.refused,
          );
    if (!mounted) return;
    if (result case Err(:final message)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: ScreenTitle(S.menuRentals),
      actions: const [NotificationBell()],
    ),
    drawer: const AppDrawer(),
    body: ReloadOnSync(
      onChanged: _load,
      child: AsyncBody(
        loading: _loading,
        error: _error,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_rentals.isEmpty) EmptyListMessage(S.rentalsEmpty),
            for (final rental in _rentals)
              _RentalCard(
                rental: rental,
                onHandOver: (item) => _act(item, handover: true),
                onReturn: (item) => _act(item, handover: false),
              ),
          ],
        ),
      ),
    ),
  );
}

class _RentalCard extends StatelessWidget {
  const _RentalCard({
    required this.rental,
    required this.onHandOver,
    required this.onReturn,
  });

  final Rental rental;
  final void Function(RentalItem) onHandOver;
  final void Function(RentalItem) onReturn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Як і прострочений інструмент: смужка з позначкою, а не заливка всієї картки.
    return SizedBox(
      width: double.infinity,
      child: StripeCard(
        stripe: rental.isOverdue ? theme.colorScheme.error : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rental.renterName, style: theme.textTheme.titleMedium),
              Text(
                S.rentalDue(formatDateTime(rental.dueAt)),
                style: theme.textTheme.bodySmall,
              ),
              if (rental.isOverdue) StatusPill(S.overdue, alert: true),
              for (final item in rental.items) ...[
                const Divider(),
                Text(
                  item.title.isEmpty ? '—' : item.title,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  [
                    item.returnedAt != null
                        ? S.rentalReturned
                        : item.handedOverAt != null
                        ? S.rentalHanded
                        : S.rentalWaiting,
                    if (item.pending) S.shiftPending,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                // Дія — окремим рядком: на вузькому екрані кнопка не тисне назву.
                if (item.returnedAt == null) const SizedBox(height: 8),
                if (item.returnedAt == null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: item.handedOverAt == null
                        ? TextButton(
                            onPressed: () => onHandOver(item),
                            child: Text(S.rentalHandover),
                          )
                        : FilledButton.tonal(
                            onPressed: () => onReturn(item),
                            child: Text(S.rentalReturn),
                          ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Outcome {
  const _Outcome({
    required this.saved,
    required this.refused,
    this.photo,
    this.damaged = false,
    this.note,
  });

  final VoidCallback saved;
  final VoidCallback refused;
  final PickedPhoto? photo;
  final bool damaged;
  final String? note;
}

/// Фото стану (і пошкодження при поверненні) перед позначкою.
class _ItemSheet extends StatefulWidget {
  const _ItemSheet({required this.item, required this.handover});

  final RentalItem item;
  final bool handover;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  final _note = TextEditingController();
  PickedPhoto? get _photo => _draft.photos.firstOrNull?.photo;
  bool _damaged = false;
  String? _error;

  /// Чернетка: знімок і опис переживають дотик повз вікно, блокування й закриття застосунку.
  late final FormDraft _draft;
  late final AuthRepository _auth;

  @override
  void initState() {
    super.initState();
    _auth = context.read();
    _draft = context.read<FormDraftStore>().open(
      'rental:${widget.handover ? 'out' : 'in'}:${widget.item.id}',
      route: Routes.rentals,
      fields: () => {'note': _note.text, 'damaged': _damaged},
      lifetime: FormDraftStore.evidenceLifetime,
    );
    if (_draft.restored case final saved?) {
      _note.text = saved['note']! as String;
      _damaged = saved['damaged']! as bool;
    }
    _draft.ready();
  }

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _note.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    try {
      final photo = await context.read<PhotoPickerService>().withOutline(
        context,
        genericToolOutline,
        S.tool,
      );
      if (photo != null) _draft.setPhotos([(slot: 'photo', photo: photo)]);
      if (mounted) setState(() => _error = null);
    } on Exception catch (e) {
      if (mounted) setState(() => _error = photoError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.handover ? S.rentalHandover : S.rentalReturn;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$title: ${widget.item.title}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(S.rentalPhotoHint),
          const SizedBox(height: 8),
          if (_photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                _photo!.bytes,
                height: 160,
                fit: BoxFit.cover,
                cacheHeight: decodeWidth(context, 160),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _shoot,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(
              _photo == null ? S.rentalTakePhoto : S.rentalRetakePhoto,
            ),
          ),
          if (_error case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (needsAppSettings(_error)) const OpenSettingsButton(),
          if (!widget.handover) ...[
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _damaged,
              title: Text(S.rentalDamaged),
              onChanged: (v) => setState(() => _damaged = v ?? false),
            ),
            if (_damaged)
              TextField(
                controller: _note,
                maxLines: 2,
                decoration: InputDecoration(
                  label: FieldLabel(S.rentalDamageNote),
                  border: OutlineInputBorder(),
                ),
              ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              if (_damaged && _note.text.trim().isEmpty) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(S.rentalNeedNote)));
                return;
              }
              Navigator.pop(
                context,
                _Outcome(
                  saved: _draft.finish,
                  refused: _draft.reopen,
                  photo: _photo,
                  damaged: _damaged,
                  note: _note.text.trim(),
                ),
              );
            },
            child: Text(title),
          ),
        ],
      ),
    );
  }
}
