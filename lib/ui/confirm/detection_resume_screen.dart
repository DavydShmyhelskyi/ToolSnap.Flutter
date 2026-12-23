import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_draft.dart';
import '../../data/models/detection_models.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/repositories/detection_repository.dart';
import '../../routing/routes.dart';
import '../../utils/result.dart';
import '../core/home_back_scope.dart';
import 'confirm_screen.dart';
import '../core/widgets.dart';

/// Підтвердження результату розпізнавання за адресою `/detection/<jobId>`.
/// Відкривається після зйомки, з push «результат готовий» і після блокування PIN:
/// результат береться з чернетки на телефоні, а якщо його там ще немає — з сервера.
class DetectionResumeScreen extends StatefulWidget {
  const DetectionResumeScreen({super.key, required this.jobId, this.delay});

  final String jobId;

  /// Для тестів: пауза між перевірками статусу.
  final Future<void> Function(Duration)? delay;

  @override
  State<DetectionResumeScreen> createState() => _DetectionResumeScreenState();
}

class _DetectionResumeScreenState extends State<DetectionResumeScreen> {
  late final DetectionDraftStore _drafts;
  bool _leaving = false;
  DetectionDraft? _draft;

  /// Збережене підтвердження: дію вже надсилали, але сервер її відхилив.
  DetectionResult? _refused;
  String? _error;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    // Читаємо тут: у dispose звертатися до context уже не можна.
    _drafts = context.read();
    _drafts.activeJobId = widget.jobId;
    unawaited(_load());
  }

  Future<void> _load() async {
    final draft = _drafts.load();
    if (draft == null || draft.jobId != widget.jobId) {
      for (final mode in CaptureMode.values) {
        final saved = _drafts.unfinishedConfirm(mode);
        if (saved?.jobId == widget.jobId) {
          setState(() => _refused = saved);
          return;
        }
      }
      // Чернетки вже немає. Дотик по старому push має показати, що сталося насправді.
      final status = await context.read<DetectionRepository>().jobStatus(
        widget.jobId,
      );
      if (_disposed) return;
      final cancelled =
          _drafts.pendingCancels.contains(widget.jobId) ||
          status is Ok<DetectionJobStatus> &&
              status.value.state == DetectionJobState.cancelled;
      setState(
        () => _error = cancelled
            ? S.detectionCancelled
            : S.detectionDraftMissing,
      );
      return;
    }
    if (draft.ready) {
      setState(() => _draft = draft);
      return;
    }

    // Результату ще немає (push прийшов раніше за опитування) — питаємо сервер.
    final detection = context.read<DetectionRepository>();
    final delay = widget.delay ?? Future<void>.delayed;
    for (var attempt = 0; attempt < 40 && !_disposed; attempt++) {
      switch (await detection.jobStatus(widget.jobId)) {
        case Ok(value: final status)
            when status.state == DetectionJobState.ready:
          if (status.detections.isEmpty) return _fail(S.nothingDetected);
          final ready = draft.withDetections(status.detections);
          await _drafts.save(ready);
          if (!_disposed) setState(() => _draft = ready);
          return;
        case Ok(value: final status)
            when status.state == DetectionJobState.failed:
          return _fail(S.detectionFailed);
        case Ok(value: final status)
            when status.state == DetectionJobState.cancelled:
          return _fail(S.detectionCancelled);
        case Ok():
          await delay(const Duration(seconds: 3));
        case Err(:final message) when message == S.noConnection:
          await delay(const Duration(seconds: 3));
        case Err(:final message):
          return _fail(message);
      }
    }
    if (!_disposed) setState(() => _error = S.detectionTakesLong);
  }

  /// Фото лишаються: екран зйомки поверне їх, щоб повторити або обрати вручну.
  Future<void> _fail(String message) async {
    await _drafts.clear();
    if (!_disposed) setState(() => _error = message);
  }

  /// Фото зйомки цього завдання більше не потрібні.
  void _clearPhotos() {
    final draft = _drafts.load();
    if (draft != null && draft.jobId == widget.jobId) {
      _drafts.clearPhotos(draft.mode);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    if (_drafts.activeJobId == widget.jobId) _drafts.activeJobId = null;
    // Екран закрили самі (підтвердили чи пішли назад) — чернетка більше не потрібна.
    // Блокування PIN, сповіщення чи кінець сесії її лишають.
    if (_leaving) {
      _clearPhotos();
      unawaited(_drafts.clear());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_refused ?? _draft?.toResult() case final result?) {
      return ConfirmScreen(
        result: result,
        onLeave: () => _leaving = true,
      );
    }

    return HomeBackScope(
      onLeave: () => _leaving = true,
      builder: (context, leading) => Scaffold(
        appBar: AppBar(
          leading: leading,
          title: ScreenTitle(S.detectionResumeTitle),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _error == null
              ? Column(
                  children: [
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Text(S.stageDetectWaiting),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(liveRegion: true, child: Text(_error!)),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        _leaving = true;
                        context.go(Routes.home);
                      },
                      child: Text(S.toHome),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
