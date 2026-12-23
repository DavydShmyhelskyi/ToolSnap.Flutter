import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/work_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/form_draft_store.dart';
import '../../data/repositories/work_edit_repository.dart';
import '../../data/services/device_services.dart';
import '../../data/sync/pending_action.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/search_picker.dart';
import '../core/widgets.dart';

/// Показує, чим закінчилось збереження: надіслано, чернетка чи відмова.
Future<bool> saveEdit(
  BuildContext context,
  EditDraft draft, {
  void Function(Object? photo)? uploaded,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await context.read<WorkEditRepository>().save(
    draft,
    uploaded: uploaded,
  );
  messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        Ok(value: true) => S.editSent,
        Ok() => S.editDrafted(formatDateTime(draft.deadline.toUtc())),
        Err(:final message) => message,
      }),
    ),
  );
  return result is Ok;
}

/// Чернетки, які чекають підтвердження: без нього нічого не надсилається.
class EditDrafts extends StatelessWidget {
  const EditDrafts({super.key});

  /// Разом із правкою зникають її фото й текст, тож перепитуємо.
  Future<bool> _sureToDiscard(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(S.editDiscardTitle),
          content: Text(S.editDiscardText),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(S.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(S.removeItem),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<WorkEditRepository>();
    final drafts = repository.drafts;
    if (drafts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.confirmEdits, style: Theme.of(context).textTheme.titleMedium),
        for (final draft in drafts)
          Card(
            child: ListTile(
              title: Text(draft.title),
              subtitle: Text(
                S.editDeadline(formatDateTime(draft.deadline.toUtc())),
              ),
              trailing: Wrap(
                children: [
                  IconButton(
                    tooltip: S.evidenceConfirm,
                    icon: const Icon(Icons.check),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final result = await repository.confirm(draft);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(switch (result) {
                            Ok() => S.editSent,
                            Err(:final message) => message,
                          }),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: S.removeItem,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (await _sureToDiscard(context)) {
                        repository.discard(draft.id);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Додати зміну вручну чи виправити свою: початок, кінець, перерва, причина.
class ShiftEditScreen extends StatefulWidget {
  const ShiftEditScreen({super.key, required this.locations, this.shift});

  final Map<String, String> locations;
  final WorkShift? shift;

  @override
  State<ShiftEditScreen> createState() => _ShiftEditScreenState();
}

class _ShiftEditScreenState extends State<ShiftEditScreen> {
  late DateTime _start =
      widget.shift?.startedAt.toLocal() ??
      DateTime.now().subtract(const Duration(hours: 8));
  late DateTime _end = widget.shift?.endedAt?.toLocal() ?? DateTime.now();
  late DateTime? _breakStart = widget.shift?.breaks.firstOrNull?.startedAt
      .toLocal();
  late DateTime? _breakEnd = widget.shift?.breaks.firstOrNull?.endedAt
      ?.toLocal();
  late String? _location =
      widget.shift?.locationId ?? widget.locations.keys.firstOrNull;
  final _reason = TextEditingController();
  String? _error;
  bool _saving = false;

  /// Чернетка: набране переживає блокування й закриття застосунку.
  late final FormDraft _draft;
  late final AuthRepository _auth;

  @override
  void initState() {
    super.initState();
    _auth = context.read();
    _draft = context.read<FormDraftStore>().open(
      'shift:${widget.shift?.id ?? 'new'}',
      route: Routes.workTime,
      fields: () => {
        'start': _start.toIso8601String(),
        'end': _end.toIso8601String(),
        'breakStart': _breakStart?.toIso8601String(),
        'breakEnd': _breakEnd?.toIso8601String(),
        'location': _location,
        'reason': _reason.text,
      },
    );
    if (_draft.restored case final saved?) {
      DateTime? time(String key) =>
          DateTime.tryParse(saved[key] as String? ?? '');
      _start = time('start') ?? _start;
      _end = time('end') ?? _end;
      _breakStart = time('breakStart');
      _breakEnd = time('breakEnd');
      _reason.text = saved['reason'] as String? ?? '';
      final location = saved['location'] as String?;
      if (widget.shift != null || widget.locations.containsKey(location)) {
        _location = location;
      }
    }
    _draft.ready();
  }

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _reason.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime current) async {
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    return time == null
        ? null
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Widget _moment(
    String label,
    DateTime? value,
    ValueChanged<DateTime> set, {
    VoidCallback? clear,
  }) => ListTile(
    title: Text(label),
    subtitle: Text(value == null ? '—' : formatDateTime(value.toUtc())),
    trailing: clear == null || value == null
        ? const Icon(Icons.edit_calendar_outlined)
        : IconButton(
            tooltip: S.removeItem,
            icon: const Icon(Icons.close),
            onPressed: () => setState(clear),
          ),
    onTap: () async {
      final picked = await _pick(value ?? _start);
      if (picked != null && mounted) setState(() => set(picked));
    },
  );

  Future<void> _save() async {
    if (_reason.text.trim().isEmpty) {
      setState(() => _error = S.editReasonRequired);
      return;
    }
    if ((_breakStart == null) != (_breakEnd == null)) {
      setState(() => _error = S.breakIncomplete);
      return;
    }
    final shift = widget.shift;
    final repository = context.read<WorkEditRepository>();
    final draft = EditDraft(
      id: shift?.id ?? newUuid(),
      kind: shift == null ? EditDraft.shiftAdd : EditDraft.shiftEdit,
      title: '${S.menuWorkTime}: ${formatDateTime(_start.toUtc())}',
      // Для правки строк рахується від уже записаної дати.
      deadline: repository.deadlineFor(shift?.startedAt ?? _start),
      data: {
        'shiftId': shift?.id,
        'locationId': _location,
        'startedAt': _start.toUtc().toIso8601String(),
        'endedAt': _end.toUtc().toIso8601String(),
        'breaks': [
          if (_breakStart != null && _breakEnd != null)
            {
              'startedAt': _breakStart!.toUtc().toIso8601String(),
              'endedAt': _breakEnd!.toUtc().toIso8601String(),
            },
          // Сервер замінює весь список: перерви, яких на екрані немає, теж надсилаємо.
          for (final other in shift?.breaks.skip(1) ?? const <WorkBreak>[])
            if (other.endedAt case final ended?)
              {
                'startedAt': other.startedAt.toUtc().toIso8601String(),
                'endedAt': ended.toUtc().toIso8601String(),
              },
        ],
        'reason': _reason.text.trim(),
      },
    );
    setState(() => _saving = true);
    final saved = await saveEdit(context, draft);
    if (saved) _draft.finish();
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: ScreenTitle(widget.shift == null ? S.addShift : S.editShift),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.shift == null)
          SearchPickerField<String>(
            label: S.shiftChooseLocation,
            value: _location,
            options: widget.locations.keys.toList(),
            title: (id) => widget.locations[id] ?? '—',
            onChanged: (id) => setState(() => _location = id),
          ),
        _moment(S.shiftFrom, _start, (v) => _start = v),
        _moment(S.shiftTo, _end, (v) => _end = v),
        _moment(
          S.breakFrom,
          _breakStart,
          (v) => _breakStart = v,
          clear: () => _breakStart = null,
        ),
        _moment(
          S.breakTo,
          _breakEnd,
          (v) => _breakEnd = v,
          clear: () => _breakEnd = null,
        ),
        TextField(
          controller: _reason,
          maxLength: 500,
          decoration: InputDecoration(label: FieldLabel(S.editReason)),
        ),
        if (_error case final error?)
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(S.savePlain),
        ),
      ],
    ),
  );
}

/// Опис і фото свого звіту. Прибрані фото не стираються.
class ReportEditScreen extends StatefulWidget {
  const ReportEditScreen({super.key, required this.report});

  final WorkReport report;

  @override
  State<ReportEditScreen> createState() => _ReportEditScreenState();
}

class _ReportEditScreenState extends State<ReportEditScreen> {
  late final _note = TextEditingController(text: widget.report.note);
  final _removed = <String>{};
  bool _saving = false;

  /// Чернетка форми: опис і нові фото переживають блокування й закриття застосунку.
  late final FormDraft _draft;
  late final AuthRepository _auth;

  List<PickedPhoto> get _added => [for (final p in _draft.photos) p.photo];

  @override
  void initState() {
    super.initState();
    _auth = context.read();
    // Правка, що вже чекає, — новіша за копію звіту: починаємо з її тексту.
    final waiting = context.read<WorkEditRepository>().waiting(
      widget.report.id,
    );
    if (waiting != null) {
      _note.text = waiting.data['note'] as String? ?? _note.text;
      _removed.addAll(
        (waiting.data['removed'] as List<Object?>? ?? const []).cast(),
      );
    }
    _draft = context.read<FormDraftStore>().open(
      'report:${widget.report.id}',
      route: Routes.workReports,
      fields: () => {
        'note': _note.text,
        'removed': [..._removed],
      },
    );
    if (_draft.restored case final saved?) {
      _note.text = saved['note'] as String? ?? _note.text;
      _removed
        ..clear()
        ..addAll((saved['removed'] as List<Object?>? ?? const []).cast());
    }
    _draft
      ..onRecovered = (() => setState(() {}))
      ..ready();
  }

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _note.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final messenger = ScaffoldMessenger.of(context);
    _draft.expectPhoto('photo');
    try {
      final photo = await context.read<PhotoPickerService>().fromCamera();
      if (photo == null) return;
      _draft.setPhotos([..._draft.photos, (slot: 'photo', photo: photo)]);
      if (mounted) setState(() {});
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(photoError(e))));
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final report = widget.report;
    final repository = context.read<WorkEditRepository>();
    final unsent = [
      for (final photo in _draft.photos)
        (photo, WorkEditRepository.photoData(photo.photo)),
    ];
    final draft = EditDraft(
      id: report.id,
      kind: EditDraft.report,
      title: '${S.menuWorkReports}: ${formatDateTime(report.occurredAt)}',
      deadline: repository.deadlineFor(report.occurredAt),
      data: {
        'reportId': report.id,
        'note': _note.text.trim(),
        'added': [for (final (_, data) in unsent) data],
        'removed': [..._removed],
      },
    );
    final saved = await saveEdit(
      context,
      draft,
      uploaded: (sent) {
        unsent.removeWhere((entry) => identical(entry.$2, sent));
        _draft.setPhotos([for (final (photo, _) in unsent) photo]);
      },
    );
    // Правка на сервері або в чернетках, що чекають підтвердження.
    if (saved) _draft.finish();
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: ScreenTitle(S.editReport)),
    // Поки правка відправляється, зміни в неї вже не потрапили б.
    body: AbsorbPointer(
      absorbing: _saving,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _note,
            minLines: 3,
            maxLines: 8,
            maxLength: 2000,
            decoration: InputDecoration(label: FieldLabel(S.reportNote)),
          ),
          for (final (index, id) in widget.report.photoIds.indexed)
            CheckboxListTile(
              value: _removed.contains(id),
              title: Text(S.removePhotoNumber(index + 1)),
              onChanged: (value) => setState(
                () => value ?? false ? _removed.add(id) : _removed.remove(id),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text('${S.addPhotoLabel} (${_added.length})'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(S.savePlain),
          ),
        ],
      ),
    ),
  );
}
