import 'dart:async';
import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/damage_models.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/vehicle_models.dart' show VehicleMark;
import '../../data/repositories/damage_repository.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../../utils/result.dart';
import '../core/evidence.dart';
import '../core/home_back_scope.dart';
import '../core/widgets.dart';

/// Про що репорт і на якому кроці його подають.
class DamageTarget {
  const DamageTarget({
    required this.title,
    required this.stage,
    this.toolId,
    this.vehicleId,
  });

  factory DamageTarget.fromJson(Map<String, Object?> json) => DamageTarget(
    title: json['title']! as String,
    stage: json['stage']! as String,
    toolId: json['toolId'] as String?,
    vehicleId: json['vehicleId'] as String?,
  );

  Map<String, Object?> toJson() => {
    'title': title,
    'stage': stage,
    'toolId': toolId,
    'vehicleId': vehicleId,
  };

  final String title;

  /// `card`, `take`, `return` або `accept`.
  final String stage;
  final String? toolId;
  final String? vehicleId;
}

Future<void> openDamageReport(BuildContext context, DamageTarget target) =>
    context.push(Routes.damageReport, extra: target);

/// Опис, критичність і кілька фото з камери; рахунок за ремонт — пізніше.
class DamageReportScreen extends StatefulWidget {
  const DamageReportScreen({super.key, required this.target});

  final DamageTarget target;

  @override
  State<DamageReportScreen> createState() => _DamageReportScreenState();
}

class _DamageReportScreenState extends State<DamageReportScreen> {
  static const _types = ['failure', 'accident', 'engine', 'tires', 'other'];

  final _description = TextEditingController();
  final _place = TextEditingController();
  final _usage = TextEditingController();
  final _photos = <PickedPhoto>[];
  final _gate = PhotoGate();
  String _severity = 'partial';
  String _type = 'failure';
  String? _message;
  bool _sending = false;

  bool get _vehicle => widget.target.vehicleId != null;

  late final DetectionDraftStore _drafts;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // Читаємо тут: у dispose звертатися до context уже не можна.
    _drafts = context.read();
    _restore();
    for (final controller in [_description, _place, _usage]) {
      controller.addListener(_save);
    }
    _save();
  }

  /// Форму, перервану PIN-кодом, відновлюємо для того самого інструмента чи техніки.
  void _restore() {
    final saved = _drafts.savedReport;
    final target = widget.target;
    if (saved == null ||
        saved['stage'] != target.stage ||
        saved['toolId'] != target.toolId ||
        saved['vehicleId'] != target.vehicleId) {
      _drafts.clearReport();
      return;
    }
    _severity = saved['severity']! as String;
    _type = saved['type']! as String;
    _description.text = saved['description']! as String;
    _place.text = saved['place']! as String;
    _usage.text = saved['usage']! as String;
    _photos.addAll(_drafts.reportPhotos);
  }

  /// Поки репорт відправляється, він уже в черзі: чернетки немає й писати її не можна.
  void _save() {
    if (!_sending) _drafts.saveReport(_fields());
  }

  Map<String, Object?> _fields() => {
    ...widget.target.toJson(),
    'severity': _severity,
    'type': _type,
    'description': _description.text,
    'place': _place.text,
    'usage': _usage.text,
  };

  @override
  void dispose() {
    // Стираємо, лише коли людина вийшла сама: блокування PIN чи сповіщення форму лишають.
    if (_leaving) _drafts.clearReport();
    _description.dispose();
    _place.dispose();
    _usage.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    try {
      final picker = context.read<PhotoPickerService>();
      final toolId = widget.target.toolId;
      final outline = toolId == null
          ? genericVehicleOutline
          : context.read<DamageRepository>().toolOutline(toolId);
      final result = await _gate.shoot(
        picker,
        camera: () => picker.withOutline(
          context,
          outline,
          widget.target.title,
          vehicle: _vehicle,
        ),
      );
      if (result.photo case final photo?) {
        // Одразу в базу: поки працювала камера, екран міг закритися за PIN-кодом.
        _drafts.saveReportPhotos(
          mounted ? [..._photos, photo] : [..._drafts.reportPhotos, photo],
        );
      }
      if (!mounted) return;
      setState(() {
        _message = result.message;
        if (result.photo case final photo?) _photos.add(photo);
      });
    } on Exception catch (e) {
      if (mounted) setState(() => _message = photoError(e));
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    if (_description.text.trim().isEmpty) {
      setState(() => _message = S.damageNoteRequired);
      return;
    }
    if (_photos.isEmpty) {
      setState(() => _message = S.damagePhotoRequired);
      return;
    }
    final form = _fields();
    final photos = [..._photos];
    setState(() => _sending = true);
    final result = await context.read<DamageRepository>().report(
      stage: widget.target.stage,
      severity: _severity,
      description: _description.text.trim(),
      photos: photos,
      saved: _drafts.clearReport,
      // Екран міг тим часом закритися за PIN-кодом: форма чекатиме на нього.
      refused: () {
        _drafts
          ..saveReport(form)
          ..saveReportPhotos(photos);
      },
      toolId: widget.target.toolId,
      vehicleId: widget.target.vehicleId,
      type: _vehicle ? _type : null,
      place: _vehicle && _place.text.trim().isNotEmpty
          ? _place.text.trim()
          : null,
      usage: _vehicle ? int.tryParse(_usage.text.trim()) : null,
    );
    if (!mounted) return;
    switch (result) {
      case Ok():
        _leaving = true;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.damageSent)));
        // Після PIN екран може стояти в стеку сам.
        context.canPop() ? context.pop() : context.go(Routes.home);
      case Err(:final message):
        setState(() {
          _sending = false;
          _message = message;
        });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (_, _) => _leaving = true,
    child: _form(context),
  );

  Widget _form(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: homeBackButton(context),
      title: ScreenTitle(S.reportDamage),
      // Довга назва не впирається в край екрана.
      actions: const [SizedBox(width: 16)],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          widget.target.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (_vehicle) ...[
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(label: FieldLabel(S.damageType)),
            items: [
              for (final type in _types)
                DropdownMenuItem(
                  value: type,
                  child: Text(S.damageTypeName(type)),
                ),
            ],
            onChanged: (value) {
              _type = value ?? _type;
              _save();
            },
          ),
          const SizedBox(height: 16),
        ],
        Text(S.severityTitle),
        RadioGroup<String>(
          groupValue: _severity,
          onChanged: (value) {
            setState(() => _severity = value ?? _severity);
            _save();
          },
          child: Column(
            children: [
              for (final severity in const ['minor', 'partial', 'broken'])
                RadioListTile<String>(
                  value: severity,
                  title: Text(S.severityName(severity)),
                ),
            ],
          ),
        ),
        TextField(
          controller: _description,
          minLines: 2,
          maxLines: 5,
          maxLength: 2000,
          decoration: InputDecoration(label: FieldLabel(S.damageNote)),
        ),
        const SizedBox(height: 8),
        if (_vehicle) ...[
          TextField(
            controller: _place,
            decoration: InputDecoration(label: FieldLabel(S.damagePlace)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _usage,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(label: FieldLabel(S.usageLabel)),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: _sending ? null : _shoot,
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text('${S.camera} (${_photos.length})'),
        ),
        if (_photos.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final photo in _photos)
                PhotoTile(
                  bytes: photo.bytes,
                  onRemove: () {
                    setState(() => _photos.remove(photo));
                    _drafts.saveReportPhotos(_photos);
                  },
                ),
            ],
          ),
        ],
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
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _sending ? null : _send,
          child: Text(S.damageSend),
        ),
      ],
    ),
  );
}

/// Перед взяттям пошкодженого, а також техніки в ремонті чи на ТО: «Продовжити взяття» чи
/// «Скасувати». Причину беремо з невирішених репортів. Списану техніку взяти не можна.
/// `true` — можна брати (попереджати нема про що або працівник погодився).
Future<bool> confirmDamaged(
  BuildContext context, {
  String? toolId,
  String? vehicleId,
}) async {
  final repository = context.read<DamageRepository>();
  final reports = repository.openFor(toolId: toolId, vehicleId: vehicleId);
  final mark = vehicleId == null ? null : repository.vehicleMark(vehicleId);
  if (mark == VehicleMark.writtenOff) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.vehicleWrittenOff)));
    return false;
  }
  if (reports.isEmpty && mark == null) return true;

  final proceed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.warning_amber_rounded),
      title: Text(switch (mark) {
        VehicleMark.repair => S.vehicleInRepair,
        VehicleMark.service => S.vehicleInService,
        _ => S.damagedWarningTitle,
      }),
      // Разом із заголовком: у ландшафті фото інакше стискалося б до смужки.
      scrollable: true,
      content: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (reports.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(S.conditionNoReason),
              ),
            for (final r in reports)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${S.severityName(r.severity)}\n${r.description}'),
                    _ReportPhoto(photo: repository.photo(r)),
                  ],
                ),
              ),
            if (mark != null) Text(S.conditionAdminsTold),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(S.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(S.continueTaking),
        ),
      ],
    ),
  );
  if (proceed != true) return false;
  for (final r in reports) {
    // У черзі одразу; відповіді сервера не чекаємо: на слабкому зв'язку це до 10 с на кожен.
    unawaited(repository.acknowledge(r.id));
  }
  return true;
}

/// Фото з репорту в попередженні; поки вантажиться чи без мережі — порожньо.
class _ReportPhoto extends StatelessWidget {
  const _ReportPhoto({required this.photo});

  final Future<Uint8List?> photo;

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: photo,
    builder: (context, snapshot) => switch (snapshot.data) {
      final bytes? => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Image.memory(
          bytes,
          height: 120,
          fit: BoxFit.cover,
          cacheHeight: decodeWidth(context, 120),
          semanticLabel: S.damagePhotoLabel,
        ),
      ),
      null => const SizedBox.shrink(),
    },
  );
}
