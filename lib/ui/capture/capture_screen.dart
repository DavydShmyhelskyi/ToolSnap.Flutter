import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/damage_models.dart';
import '../../data/models/detection_models.dart';
import '../../data/repositories/detection_draft_store.dart';
import '../../data/services/device_services.dart';
import '../../routing/routes.dart';
import '../core/home_back_scope.dart';
import '../core/widgets.dart';
import 'capture_view_model.dart';
import 'scan_view.dart';

/// Зйомка або вибір фото й запуск розпізнавання.
/// Один екран для «взяти» та «повернути» — відрізняється лише [mode].
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key, required this.mode});

  final CaptureMode mode;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  late final CaptureViewModel _viewModel;
  late final DetectionDraftStore _drafts;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // Читаємо тут: у dispose звертатися до context уже не можна.
    _drafts = context.read();
    _viewModel = CaptureViewModel(
      mode: widget.mode,
      geolocation: context.read(),
      picker: context.read(),
      detection: context.read(),
      subscription: context.read(),
      drafts: _drafts,
    );
    // Підтвердження цього режиму перервали (закрили застосунок): продовжуємо з нього,
    // інакше нова зйомка стерла б його фото й вибір.
    final unfinished = _viewModel.scanned == null
        ? _drafts.unfinishedConfirm(widget.mode)
        : null;
    if (unfinished != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(unfinished);
      });
      return;
    }
    // Повернулися після блокування PIN чи виходу з екрана: чекаємо далі ту саму зйомку.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open(_viewModel.resumeDraft);
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    // Людина вийшла сама або перейшла до підтвердження — фото тут більше не потрібні.
    // Лишаємо їх після блокування PIN, натиснутого сповіщення чи кінця сесії, а також
    // поки сервер ще розпізнає (тоді їх поверне «Скасувати»).
    final job = _drafts.load();
    final waiting = job != null && job.mode == widget.mode && !job.ready;
    if (_leaving && !waiting) {
      _drafts.clearPhotos(widget.mode);
      _drafts.saveScanned(widget.mode, null);
    }
    super.dispose();
  }

  Future<void> _open(Future<DetectionResult?> Function() run) async {
    final result = await run();
    if (result == null || !mounted) return;
    // Пояснення, чому вибір ручний (наприклад, вичерпано денний ліміт).
    if (_viewModel.error case final message?) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
    _show(result);
  }

  void _show(DetectionResult result) {
    _leaving = true;
    // Підтвердження замінює екран зйомки: «назад» веде на головну. Результат із черги
    // відкривається за адресою завдання — її можна відновити після PIN і з push.
    switch (result.jobId) {
      case final jobId?:
        context.pushReplacement(detectionRoute(jobId));
      case null:
        context.pushReplacement(Routes.confirm, extra: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HomeBackScope(
      onLeave: () => _leaving = true,
      builder: (context, leading) => Scaffold(
        appBar: AppBar(
          leading: leading,
          title: ScreenTitle(switch (widget.mode) {
            CaptureMode.take => S.takeTitle,
            CaptureMode.return_ => S.returnTitle,
          }),
        ),
        body: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final vm = _viewModel;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Помилка — угорі й оголошується скрінрідером (docs/ui-ux.md, В2).
                if (vm.error case final error?) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                  if (needsAppSettings(error)) ...[
                    const SizedBox(height: 8),
                    const OpenSettingsButton(),
                  ],
                  // Далеко від локації: відстань, точність GPS і нове вимірювання (В1).
                  if (vm.far case final far?) ...[
                    const SizedBox(height: 8),
                    Text(far.text),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: vm.busy ? null : vm.refreshLocation,
                      icon: const Icon(Icons.my_location),
                      label: Text(S.refreshLocation),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
                if (vm.info case final info?) ...[
                  Semantics(liveRegion: true, child: Text(info)),
                  const SizedBox(height: 16),
                ],
                // Під час розпізнавання на екрані лише знімок і промінь.
                if (vm.scanned case final scanned?) ...[
                  Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(
                        scanned.viaQr
                            ? Icons.qr_code_2
                            : Icons.handyman_outlined,
                      ),
                      title: Text(scanned.title),
                      trailing: vm.busy
                          ? null
                          : IconButton(
                              tooltip: S.qrForget,
                              onPressed: vm.forgetScanned,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (!vm.busy) ...[
                  Text(vm.scanned == null ? S.captureHint : S.knownToolHint),
                  const SizedBox(height: 16),
                  _CameraButton(
                    first: vm.photos.isEmpty,
                    onPressed: () => vm.addFromCamera(
                      camera: () => context
                          .read<PhotoPickerService>()
                          .withOutline(context, genericToolOutline, S.tool),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (!vm.busy && vm.photos.isNotEmpty)
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    children: [
                      for (final photo in vm.photos)
                        Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              // Плитка — третина ширини екрана (В5).
                              child: Image.memory(
                                photo.bytes,
                                fit: BoxFit.cover,
                                cacheWidth: decodeWidth(
                                  context,
                                  MediaQuery.sizeOf(context).width / 3,
                                ),
                              ),
                            ),
                            if (!vm.busy)
                              Align(
                                alignment: Alignment.topRight,
                                child: IconButton.filledTonal(
                                  tooltip: S.removePhoto,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => vm.remove(photo),
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                const SizedBox(height: 24),
                if (vm.stage case final stage?) ...[
                  if (vm.photos.firstOrNull case final photo?)
                    ScanView(photo: photo, stage: stage)
                  else ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Text(stage, textAlign: TextAlign.center),
                    ),
                  ],
                  if (vm.canCancel) ...[
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: vm.cancel,
                      child: Text(S.cancelDetection),
                    ),
                  ],
                ] else if (vm.scanned != null)
                  FilledButton(
                    onPressed: vm.canRecognize
                        ? () => _open(vm.chooseManually)
                        : null,
                    child: Text(S.qrNext),
                  )
                else ...[
                  FilledButton(
                    onPressed: vm.canRecognize
                        ? () => _open(vm.recognize)
                        : null,
                    child: Text(S.recognize),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    // Без фото дію не приймуть: пояснюємо наперед, а не помилкою після дотику.
                    onPressed: vm.canRecognize
                        ? () => _open(vm.chooseManually)
                        : null,
                    child: Text(S.chooseManually),
                  ),
                  if (vm.photos.isEmpty)
                    Text(
                      S.manualNeedsPhoto,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Поки знімків немає, камера — головна дія екрана; далі головне — «Розпізнати».
class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.first, required this.onPressed});

  final bool first;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final icon = const Icon(Icons.photo_camera_outlined);
    final label = Text(S.camera);
    return first
        ? FilledButton.icon(onPressed: onPressed, icon: icon, label: label)
        : OutlinedButton.icon(onPressed: onPressed, icon: icon, label: label);
  }
}
