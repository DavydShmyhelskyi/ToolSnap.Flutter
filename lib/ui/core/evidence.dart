import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/evidence.dart';
import '../../data/services/device_services.dart';
import '../../data/services/photo_quality.dart';

/// Три невдалі спроби поспіль телефон просить перезняти, далі приймає знімок
/// з позначкою «низька якість фото»: працівник не повинен простоювати.
class PhotoGate {
  static const attempts = 3;

  int _failed = 0;

  /// Знімок камерою. `photo == null` і `message` — треба перезняти.
  Future<({PickedPhoto? photo, String? message})> shoot(
    PhotoPickerService picker,
  ) async {
    final photo = await picker.fromCamera();
    if (photo == null) return (photo: null, message: null);
    final problem = await picker.problem(photo);
    if (problem == null) {
      _failed = 0;
      return (photo: photo, message: null);
    }
    if (_failed >= attempts) {
      _failed = 0;
      return (
        photo: PickedPhoto(name: photo.name, bytes: photo.bytes, lowQuality: true),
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

const toolSlots = <PhotoSlot>[(kind: 'photo', label: S.photoOfTool)];

/// Чотири сторони; з лічильником — ще панель.
List<PhotoSlot> vehicleSlots({required bool counter}) => [
  (kind: 'front', label: S.sideFront),
  (kind: 'back', label: S.sideBack),
  (kind: 'left', label: S.sideLeft),
  (kind: 'right', label: S.sideRight),
  if (counter) (kind: 'dashboard', label: S.sideDashboard),
];

/// `null` — користувач передумав.
Future<Evidence?> showEvidenceDialog(
  BuildContext context, {
  required List<PhotoSlot> slots,
  bool askUsage = false,
}) => showDialog<Evidence>(
  context: context,
  builder: (context) => _EvidenceDialog(slots: slots, askUsage: askUsage),
);

class _EvidenceDialog extends StatefulWidget {
  const _EvidenceDialog({required this.slots, required this.askUsage});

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

  @override
  void dispose() {
    _usage.dispose();
    super.dispose();
  }

  Future<void> _shoot(String kind) async {
    final picker = context.read<PhotoPickerService>();
    try {
      final result = await (_gates[kind] ??= PhotoGate()).shoot(picker);
      if (!mounted) return;
      setState(() {
        _message = result.message;
        if (result.photo case final photo?) _photos[kind] = photo;
      });
    } on Exception {
      if (mounted) setState(() => _message = S.cameraFailed);
    }
  }

  Future<void> _done() async {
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(S.evidenceTitle),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final slot in widget.slots)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _shoot(slot.kind),
                icon: Icon(
                  _photos.containsKey(slot.kind)
                      ? Icons.check_circle
                      : Icons.photo_camera_outlined,
                ),
                label: Text(slot.label),
              ),
            ),
          if (widget.askUsage)
            TextField(
              controller: _usage,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: S.usageLabel),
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
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text(S.cancel),
      ),
      FilledButton(
        onPressed: _busy ? null : _done,
        child: const Text(S.evidenceConfirm),
      ),
    ],
  );
}
