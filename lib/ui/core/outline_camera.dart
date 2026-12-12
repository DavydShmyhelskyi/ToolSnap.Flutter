import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import 'widgets.dart';

/// Шлях `M L C Z` з абсолютними координатами в полі 100×60 (контури сервера).
Path outlinePath(String data) {
  final path = Path();
  final tokens = data.split(RegExp(r'\s+'));
  var i = 0;
  var command = '';
  double next() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp(r'^[MLCZ]$').hasMatch(tokens[i])) command = tokens[i++];
    switch (command) {
      case 'M':
        path.moveTo(next(), next());
        command = 'L';
      case 'L':
        path.lineTo(next(), next());
      case 'C':
        path.cubicTo(next(), next(), next(), next(), next(), next());
      case 'Z':
        path.close();
        command = '';
      default:
        i++;
    }
  }
  return path;
}

/// Контур поверх кадру: лише підказка, від вмісту кадру знімок не залежить.
class OutlinePainter extends CustomPainter {
  const OutlinePainter(this.path);

  final Path path;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / 100) < (size.height / 60)
        ? size.width / 100
        : size.height / 60;
    canvas
      ..translate(
        (size.width - 100 * scale) / 2,
        (size.height - 60 * scale) / 2,
      )
      ..scale(scale);
    // Темна обводка під світлою лінією: видно на будь-якому тлі.
    for (final (color, width) in [(Colors.black54, 2.0), (Colors.white, 0.8)]) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color
          ..strokeWidth = width,
      );
    }
  }

  @override
  bool shouldRepaint(OutlinePainter old) => old.path != path;
}

/// Камера з контуром і підписом («Спереду» тощо).
class OutlineCameraScreen extends StatefulWidget {
  const OutlineCameraScreen({
    super.key,
    required this.outline,
    required this.label,
    this.onUnavailable,
  });

  final String outline;
  final String label;

  /// Камеру відкрити не вдалося.
  final VoidCallback? onUnavailable;

  @override
  State<OutlineCameraScreen> createState() => _OutlineCameraScreenState();
}

class _OutlineCameraScreenState extends State<OutlineCameraScreen> {
  CameraController? _camera;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return await controller.dispose();
      setState(() => _camera = controller);
    } on Object {
      // Камера недоступна: екран закривається, далі працює системна камера.
      widget.onUnavailable?.call();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    final camera = _camera;
    if (camera == null || _busy) return;
    setState(() => _busy = true);
    final file = await camera.takePicture();
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    Navigator.pop(context, PickedPhoto(name: file.name, bytes: bytes));
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: FieldLabel(widget.label)),
      body: camera == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: CameraPreview(
                camera,
                child: CustomPaint(
                  painter: OutlinePainter(outlinePath(widget.outline)),
                ),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.large(
        onPressed: camera == null || _busy ? null : _shoot,
        tooltip: S.takeShot,
        child: const Icon(Icons.photo_camera),
      ),
    );
  }
}
