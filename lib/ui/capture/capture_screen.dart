import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../routing/routes.dart';
import 'capture_view_model.dart';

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

  @override
  void initState() {
    super.initState();
    _viewModel = CaptureViewModel(
      mode: widget.mode,
      geolocation: context.read(),
      picker: context.read(),
      detection: context.read(),
      subscription: context.read(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _open(Future<DetectionResult?> Function() run) async {
    final result = await run();
    if (result == null || !mounted) return;
    // Підтвердження замінює екран зйомки: «назад» веде на головну.
    context.pushReplacement(Routes.confirm, extra: result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (widget.mode) {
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
              const Text(S.captureHint),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: vm.busy ? null : vm.addFromCamera,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text(S.camera),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: vm.busy ? null : vm.addFromGallery,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text(S.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (vm.photos.isNotEmpty)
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
                            child: Image.memory(photo.bytes, fit: BoxFit.cover),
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
              if (vm.error case final error?) ...[
                const SizedBox(height: 16),
                Text(error, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 24),
              if (vm.stage case final stage?) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Text(stage, textAlign: TextAlign.center),
              ] else ...[
                FilledButton(
                  onPressed: vm.canRecognize ? () => _open(vm.recognize) : null,
                  child: const Text(S.recognize),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _open(vm.chooseManually),
                  child: const Text(S.chooseManually),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
