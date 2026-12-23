import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../work_time/edit_screens.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/work_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/form_draft_store.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/repositories/work_report_repository.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/search_picker.dart';
import '../core/app_drawer.dart';
import '../core/home_back_scope.dart';
import '../core/notification_bell.dart';
import '../core/reload_on_sync.dart';
import '../core/widgets.dart';
import '../core/section_tabs.dart';

/// «Фотозвіти»: мої звіти зі статусом і коментарями адміністрації.
class WorkReportsScreen extends StatefulWidget {
  const WorkReportsScreen({super.key});

  @override
  State<WorkReportsScreen> createState() => _WorkReportsScreenState();
}

class _WorkReportsScreenState extends State<WorkReportsScreen> {
  bool _loading = true;
  String? _error;
  List<WorkReport> _reports = const [];
  Map<String, String> _locations = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final reports = await context.read<WorkReportRepository>().reports();
    if (!mounted) return;
    final locations = await context.read<LocationRepository>().all();
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch ((reports, locations)) {
        case (Ok(value: final r), Ok(value: final l)):
          _reports = r;
          _locations = {for (final x in l) x.id: x.name};
          _error = null;
        case (Err(message: final m), _) || (_, Err(message: final m)):
          _error = m;
      }
    });
  }

  Future<void> _answer(WorkReport report) async {
    final answer = await showDialog<({String text, FormDraft draft})>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AnswerDialog(reportId: report.id),
    );
    if (answer == null || !mounted) return;
    final result = await context.read<WorkReportRepository>().comment(
      report.id,
      answer.text,
      saved: answer.draft.finish,
      refused: answer.draft.reopen,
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
      title: ScreenTitle(S.menuWorkReports),
      actions: const [NotificationBell()],
      bottom: const SectionTabs(current: Routes.workReports),
    ),
    drawer: const AppDrawer(),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        await context.push(Routes.workReportNew);
        await _load();
      },
      icon: const Icon(Icons.add_a_photo_outlined),
      label: Text(S.reportNew),
    ),
    body: ReloadOnSync(
      onChanged: _load,
      child: AsyncBody(
        loading: _loading,
        error: _error,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const EditDrafts(),
            if (_reports.isEmpty) EmptyListMessage(S.reportsEmpty),
            for (final report in _reports)
              _ReportCard(
                report: report,
                place: _locations[report.locationId] ?? '—',
                onAnswer: () => _answer(report),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Відповідь на «потрібні уточнення». Контролер живе разом із діалогом, тож не
/// знищується, поки діалог ще закривається.
class _AnswerDialog extends StatefulWidget {
  const _AnswerDialog({required this.reportId});

  final String reportId;

  @override
  State<_AnswerDialog> createState() => _AnswerDialogState();
}

class _AnswerDialogState extends State<_AnswerDialog> {
  final _controller = TextEditingController();

  /// Чернетка: набране переживає блокування й закриття застосунку.
  late final FormDraft _draft;
  late final AuthRepository _auth;

  @override
  void initState() {
    super.initState();
    _auth = context.read();
    _draft = context.read<FormDraftStore>().open(
      'answer:${widget.reportId}',
      route: Routes.workReports,
      fields: () => {'text': _controller.text},
    );
    _controller.text = _draft.restored?['text'] as String? ?? '';
    _draft.ready();
  }

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _controller.dispose();
    super.dispose();
  }

  void _cancel() {
    _draft.finish();
    Navigator.pop(context);
  }

  /// Чернетку стирає вже запис відповіді в чергу.
  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return _cancel();
    Navigator.pop(context, (text: text, draft: _draft));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(S.reportAnswer),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLines: 3,
      decoration: InputDecoration(hintText: S.reportAnswerHint),
    ),
    actions: [
      TextButton(onPressed: _cancel, child: Text(S.cancel)),
      FilledButton(
        onPressed: _send,
        child: Text(S.reportAnswer),
      ),
    ],
  );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.place,
    required this.onAnswer,
  });

  final WorkReport report;
  final String place;
  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = report.pending
        ? StatusChip.plain(S.reportPending, colors)
        : switch (report.status) {
            WorkReport.accepted => StatusChip.good(S.reportAccepted, colors),
            WorkReport.needsInfo => StatusChip.bad(S.reportNeedsInfo, colors),
            _ => StatusChip.waiting(S.reportSubmitted, colors),
          };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$place · ${formatDateTime(report.occurredAt)}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                status,
              ],
            ),
            const SizedBox(height: 4),
            Text(report.note),
            if (report.edited)
              Text(S.markRevised, style: theme.textTheme.labelSmall),
            if (!report.pending)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportEditScreen(report: report),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(S.editReport),
                ),
              ),
            Text(
              S.reportPhotoCount(report.photoCount),
              style: theme.textTheme.bodySmall,
            ),
            for (final comment in report.comments) ...[
              const Divider(),
              Text(
                '${comment.authorName} · ${formatDateTime(comment.createdAt)}',
                style: theme.textTheme.labelSmall,
              ),
              Text(comment.text),
            ],
            if (report.status == WorkReport.needsInfo && !report.pending)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onAnswer,
                  icon: const Icon(Icons.reply),
                  label: Text(S.reportAnswer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// «Новий звіт»: об'єкт, опис, 1–10 фото, інструмент, яким працював.
class WorkReportCreateScreen extends StatefulWidget {
  const WorkReportCreateScreen({super.key});

  @override
  State<WorkReportCreateScreen> createState() => _WorkReportCreateScreenState();
}

class _WorkReportCreateScreenState extends State<WorkReportCreateScreen> {
  final _note = TextEditingController();
  final Set<String> _tools = {};
  List<Location> _locations = const [];
  List<({String id, String title})> _myTools = const [];
  String? _locationId;
  bool _sending = false;

  /// Чернетка: опис і фото переживають блокування, закриття застосунку й вихід з екрана.
  late final FormDraft _draft;
  late final AuthRepository _auth;

  List<PickedPhoto> get _photos => [for (final p in _draft.photos) p.photo];

  void _keep(List<PickedPhoto> photos) =>
      _draft.setPhotos([for (final p in photos) (slot: 'photo', photo: p)]);

  @override
  void initState() {
    super.initState();
    _auth = context.read();
    _draft = context.read<FormDraftStore>().open(
      'report:new',
      route: Routes.workReportNew,
      fields: () => {
        'note': _note.text,
        'locationId': _locationId,
        'tools': [..._tools],
      },
    );
    if (_draft.restored case final saved?) {
      _note.text = saved['note'] as String? ?? '';
      _locationId = saved['locationId'] as String?;
      _tools.addAll((saved['tools'] as List<Object?>? ?? const []).cast());
    }
    _draft
      ..onRecovered = (() => setState(() {}))
      ..ready();
    _load();
  }

  @override
  void dispose() {
    _draft.dispose(locked: _auth.status == AuthStatus.locked);
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final locations = await context.read<LocationRepository>().all();
    if (!mounted) return;
    final mine = await context.read<WorkReportRepository>().myTools();
    if (!mounted) return;
    setState(() {
      if (locations case Ok(:final value)) {
        _locations = value.where((l) => l.isActive).toList();
        // Об'єкт із чернетки могли тим часом вимкнути.
        if (!_locations.any((l) => l.id == _locationId)) _locationId = null;
        _locationId ??= _locations.firstOrNull?.id;
      }
      _myTools = mine;
      _tools.removeWhere((id) => !mine.any((t) => t.id == id));
    });
    _draft.ready();
  }

  Future<void> _add(Future<List<PickedPhoto>> Function() pick) async {
    final messenger = ScaffoldMessenger.of(context);
    final List<PickedPhoto> picked;
    _draft.expectPhoto('photo');
    try {
      picked = await pick();
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(photoError(e))));
      return;
    }
    final all = [..._photos, ...picked];
    // Одразу в базу: поки працювала камера, екран міг закритися за PIN-кодом.
    _keep(all.take(WorkReportRepository.maxPhotos).toList());
    if (!mounted) return;
    if (all.length > WorkReportRepository.maxPhotos) {
      messenger.showSnackBar(SnackBar(content: Text(S.photosCut)));
    }
    setState(() {});
  }

  Future<void> _send() async {
    if (_sending) return;
    final messenger = ScaffoldMessenger.of(context);
    if (_photos.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(S.reportNeedPhoto)));
      return;
    }
    if (_note.text.trim().isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(S.reportNeedNote)));
      return;
    }
    setState(() => _sending = true);
    final place = _locations.firstWhere((l) => l.id == _locationId);
    final result = await context.read<WorkReportRepository>().create(
      locationId: place.id,
      locationName: place.name,
      note: _note.text.trim(),
      photos: _photos,
      toolIds: _tools.toList(),
      saved: _draft.finish,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    switch (result) {
      case Ok():
        messenger.showSnackBar(SnackBar(content: Text(S.reportSent)));
        // Після PIN екран може стояти в стеку сам.
        context.canPop() ? context.pop() : context.go(Routes.workReports);
      case Err(:final message):
        _draft.reopen();
        messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final picker = context.read<PhotoPickerService>();
    final full = _photos.length >= WorkReportRepository.maxPhotos;
    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: ScreenTitle(S.reportNew),
      ),
      // Поки звіт відправляється, його вже записано: зміни в нього не потрапили б.
      body: AbsorbPointer(
        absorbing: _sending,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SearchPickerField<Location>(
              label: S.shiftChooseLocation,
              value: _locations.where((l) => l.id == _locationId).firstOrNull,
              options: _locations,
              title: (l) => l.name,
              onChanged: (l) => setState(() => _locationId = l?.id),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 4,
              maxLength: 1000,
              decoration: InputDecoration(
                label: FieldLabel(S.reportNote),
                hintText: S.reportNoteHint,
                border: OutlineInputBorder(),
              ),
            ),
            Text(S.reportPhotos, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (index, photo) in _photos.indexed)
                  PhotoTile(
                    bytes: photo.bytes,
                    onRemove: () =>
                        setState(() => _keep(_photos..removeAt(index))),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: full
                        ? null
                        : () => _add(() async {
                            final photo = await picker.fromCamera();
                            return photo == null ? const [] : [photo];
                          }),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(S.reportAddCamera),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: full ? null : () => _add(picker.fromGallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(S.reportAddGallery),
                  ),
                ),
              ],
            ),
            if (_myTools.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                S.reportTools,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              for (final tool in _myTools)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _tools.contains(tool.id),
                  title: Text(tool.title),
                  onChanged: (on) => setState(
                    () => on ?? false
                        ? _tools.add(tool.id)
                        : _tools.remove(tool.id),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _sending || _locationId == null ? null : _send,
              icon: const Icon(Icons.send_outlined),
              label: Text(S.reportSend),
            ),
          ],
        ),
      ),
    );
  }
}
