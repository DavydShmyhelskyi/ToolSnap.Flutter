import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../damage/report_screen.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/evidence.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/form_draft_store.dart';
import '../../data/services/device_services.dart';
import '../../data/services/photo_quality.dart';
import 'widgets.dart';

/// Три невдалі спроби поспіль телефон просить перезняти, далі приймає знімок
/// з позначкою «низька якість фото»: працівник не повинен простоювати.
class PhotoGate {
  static const attempts = 3;

  int _failed = 0;

  /// Знімок камерою. `photo == null` і `message` — треба перезняти.
  Future<({PickedPhoto? photo, String? message})> shoot(
    PhotoPickerService picker, {
    Future<PickedPhoto?> Function()? camera,
  }) async {
    final photo = await (camera ?? picker.fromCamera)();
    if (photo == null) return (photo: null, message: null);
    final problem = await picker.problem(photo);
    if (problem == null) {
      _failed = 0;
      return (photo: photo, message: null);
    }
    if (_failed >= attempts) {
      _failed = 0;
      return (
        photo: PickedPhoto(
          name: photo.name,
          bytes: photo.bytes,
          lowQuality: true,
        ),
        message: null,
      );
    }
    _failed++;
    return (
      photo: null,
      message: switch (problem) {
        PhotoProblem.small => S.photoTooSmall,
        PhotoProblem.dark => S.photoTooDark,
        PhotoProblem.blurry => S.photoBlurry,
      },
    );
  }
}

/// Один потрібний знімок: `kind` — як його назвати серверу.
typedef PhotoSlot = ({String kind, String label});

final toolSlots = <PhotoSlot>[(kind: 'photo', label: S.photoOfTool)];

/// Чотири сторони; з лічильником — ще панель.
List<PhotoSlot> vehicleSlots({required bool counter, List<String>? sides}) => [
  for (final (kind, label) in [
    ('front', S.sideFront),
    ('back', S.sideBack),
    ('left', S.sideLeft),
    ('right', S.sideRight),
    ('dashboard', S.sideDashboard),
  ])
    if (sides?.contains(kind) ?? (kind != 'dashboard' || counter))
      (kind: kind, label: label),
];

/// `null` — користувач передумав. Зняте й набране чекає під [draftKey]: дотик повз вікно,
/// блокування чи закритий застосунок нічого не гублять, стирає лише «Скасувати».
/// [route] — екран, на який повернутися після PIN.
Future<Evidence?> showEvidenceDialog(
  BuildContext context, {
  required String draftKey,
  required String route,
  required List<PhotoSlot> slots,
  bool askUsage = false,
  DamageTarget? report,
  Map<String, String> outlines = const {},
}) => showDialog<Evidence>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _EvidenceDialog(
    draftKey: draftKey,
    route: route,
    slots: slots,
    askUsage: askUsage,
    report: report,
    outlines: outlines,
  ),
);

class _EvidenceDialog extends StatefulWidget {
  const _EvidenceDialog({
    required this.draftKey,
    required this.route,
    required this.slots,
    required this.askUsage,
    this.report,
    this.outlines = const {},
  });

  final String draftKey;
  final String route;

  /// Звідси ж подають репорт про пошкодження.
  final DamageTarget? report;

  /// Контур для камери за назвою знімка; лише підказка.
  final Map<String, String> outlines;

  final List<PhotoSlot> slots;
  final bool askUsage;

  @override
  State<_EvidenceDialog> createState() => _EvidenceDialogState();
}

class _EvidenceDialogState extends State<_EvidenceDialog> {
  final _photos = <String, PickedPhoto>{};
  final _gates = <String, PhotoGate>{};
  final _usage = TextEditingController();
  String? _message;
  bool _busy = false;

  late final AuthRepository _auth = context.read();
  late final FormDraft _draft;

  @override
  void initState() {
    super.initState();
    _draft = context.read<FormDraftStore>().open(
      'evidence:${widget.draftKey}',
      route: widget.route,
      fields: () => {'usage': _usage.text},
      lifetime: FormDraftStore.evidenceLifetime,
    );
    void restore() {
      for (final (:slot, :photo) in _draft.photos) {
        _photos[slot] = photo;
      }
    }

    restore();
    _draft.onRecovered = () => setState(restore);
    _usage.text = _draft.restored?['usage'] as String? ?? '';
    _draft.ready();
    _auth;
  }

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _usage.dispose();
    super.dispose();
  }

  Future<void> _shoot(PhotoSlot slot) async {
    final picker = context.read<PhotoPickerService>();
    final kind = slot.kind;
    try {
      final outline = widget.outlines[kind];
      // Без контуру знімає системна камера, і Android може тим часом закрити застосунок.
      if (outline == null) _draft.expectPhoto(kind);
      final result = await (_gates[kind] ??= PhotoGate()).shoot(
        picker,
        camera: outline == null
            ? null
            : () => picker.withOutline(
                context,
                outline,
                slot.label,
                vehicle: kind != 'photo',
              ),
      );
      if (result.photo case final photo?) {
        _photos[kind] = photo;
        // Одразу в базу: поки працювала камера, екран міг закритися за PIN-кодом.
        _draft.setPhotos([
          for (final MapEntry(:key, :value) in _photos.entries)
            (slot: key, photo: value),
        ]);
      }
      if (mounted) setState(() => _message = result.message);
    } on Exception catch (e) {
      if (mounted) setState(() => _message = photoError(e));
    }
  }

  Future<void> _done() async {
    if (_busy) return;
    if (_photos.length < widget.slots.length) {
      setState(() => _message = S.takeAllPhotos);
      return;
    }
    final usage = int.tryParse(_usage.text.trim());
    if (widget.askUsage && (usage == null || usage < 0)) {
      setState(() => _message = S.enterUsage);
      return;
    }
    setState(() => _busy = true);
    final place = await context.read<GeolocationService>().current();
    if (!mounted) return;
    Navigator.pop(
      context,
      Evidence(
        photos: _photos,
        latitude: place.latitude,
        longitude: place.longitude,
        mocked: place.mocked,
        usage: widget.askUsage ? usage : null,
        saved: _draft.finish,
        refused: _draft.reopen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(S.evidenceTitle),
    // Разом із заголовком: з відкритою клавіатурою місця обмаль.
    scrollable: true,
    content: SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final slot in widget.slots)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _shoot(slot),
                icon: Icon(
                  _photos.containsKey(slot.kind)
                      ? Icons.check_circle
                      : Icons.photo_camera_outlined,
                ),
                label: Text(slot.label),
              ),
            ),
          if (widget.report case final target?)
            TextButton.icon(
              onPressed: _busy ? null : () => openDamageReport(context, target),
              icon: const Icon(Icons.report_problem_outlined),
              label: Text(S.reportDamage),
            ),
          if (widget.askUsage)
            TextField(
              controller: _usage,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(label: FieldLabel(S.usageLabel)),
            ),
          if (_message case final message?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          if (needsAppSettings(_message)) const OpenSettingsButton(),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy
            ? null
            : () {
                _draft.finish();
                Navigator.pop(context);
              },
        child: Text(S.cancel),
      ),
      FilledButton(
        onPressed: _busy ? null : _done,
        child: Text(S.evidenceConfirm),
      ),
    ],
  );
}
