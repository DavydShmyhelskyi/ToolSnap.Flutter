import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import '../../data/models/detection_models.dart';
import '../../data/services/photo_resize.dart';
import '../../data/services/temp_photos.dart';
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
/// Масштабується за власними межами, а не за полем 100×60, щоб займати якомога
/// більше кадру.
class OutlinePainter extends CustomPainter {
  const OutlinePainter(this.path, {this.turn = false});

  final Path path;

  /// Повернути на чверть, якщо так контур більший: інструмент можна тримати
  /// як завгодно, а техніка боком не стоїть.
  final bool turn;

  /// Частка кадру, яку займає контур; решта — поля.
  static const _fill = 0.88;

  /// Прямокутник контуру в кадрі та чи його повернуто.
  static (Rect, bool) place(Rect bounds, Size size, {required bool turn}) {
    double scaleFor(double width, double height) {
      final x = size.width / width;
      final y = size.height / height;
      return (x < y ? x : y) * _fill;
    }

    final straight = scaleFor(bounds.width, bounds.height);
    final turned = scaleFor(bounds.height, bounds.width);
    final rotate = turn && turned > straight;
    final scale = rotate ? turned : straight;
    return (
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: (rotate ? bounds.height : bounds.width) * scale,
        height: (rotate ? bounds.width : bounds.height) * scale,
      ),
      rotate,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = path.getBounds();
    if (bounds.width <= 0 || bounds.height <= 0) return;
    final (rect, rotated) = place(bounds, size, turn: turn);
    final scale = rect.width / (rotated ? bounds.height : bounds.width);
    canvas.translate(rect.center.dx, rect.center.dy);
    if (rotated) canvas.rotate(-math.pi / 2);
    canvas
      ..scale(scale)
      ..translate(-bounds.center.dx, -bounds.center.dy);
    // Темна обводка під світлою лінією: видно на будь-якому тлі.
    for (final (color, width) in [(Colors.black54, 6.0), (Colors.white, 2.5)]) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color
          ..strokeWidth = width / scale,
      );
    }
  }

  @override
  bool shouldRepaint(OutlinePainter old) =>
      old.path != path || old.turn != turn;
}

/// Камера з контуром і підписом («Спереду» тощо). Після знімка показує його:
/// залишити чи перезняти.
class OutlineCameraScreen extends StatefulWidget {
  const OutlineCameraScreen({
    super.key,
    this.outline,
    required this.label,
    this.vehicle = false,
    this.onUnavailable,
    this.onDenied,
  });

  /// `null` — без рамки.
  final String? outline;
  final String label;

  /// Контур техніки: не повертається, натомість просимо повернути телефон.
  final bool vehicle;

  /// Камеру відкрити не вдалося.
  final VoidCallback? onUnavailable;

  /// Дозволу на камеру немає. Системна камера питала б його вдруге, а друга відмова в Android — остаточна.
  final VoidCallback? onDenied;

  @override
  State<OutlineCameraScreen> createState() => _OutlineCameraScreenState();
}

class _OutlineCameraScreenState extends State<OutlineCameraScreen>
    with WidgetsBindingObserver {
  /// Довше знімок не робиться: камера зависла.
  static const _shotLimit = Duration(seconds: 15);

  late final Path? _path = switch (widget.outline) {
    null => null,
    final outline => outlinePath(outline),
  };

  CameraController? _camera;

  /// Закриття попередньої камери: плагін відв'язує всі камери разом, тож нову
  /// відкриваємо лише після нього.
  Future<void> _closing = Future.value();
  bool _opening = false;
  bool _resumedWhileOpening = false;

  /// Екран уже закривається. Під час переходу назад він ще живий, а вікно дозволу щойно зникло: повторне відкриття
  /// показало б друге системне питання, після якого Android відмовляє назавжди.
  bool _leaving = false;
  bool _busy = false;
  bool _torch = false;
  String? _message;

  /// Куди торкнулися для фокуса, у частках кадру.
  Offset? _focus;

  /// Знімок, який ще треба залишити або перезняти.
  PickedPhoto? _shot;

  /// Застосунок на екрані. Доки стан невідомий, вважаємо, що так.
  bool get _active => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _turned?.cancel();
    _camera?.dispose();
    super.dispose();
  }

  /// Згорнутий застосунок камеру відпускає, інакше після повернення кадр
  /// мертвий, а інші програми її не дістануть.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_camera == null) _open();
      return;
    }
    _release();
  }

  Timer? _turned;

  /// Плагін дізнається про поворот від датчика ще до того, як повернеться екран, і якщо
  /// далі телефон нерухомий, лишає кадр боком. Тоді відкриваємо камеру заново.
  @override
  void didChangeMetrics() {
    _turned?.cancel();
    _turned = Timer(const Duration(milliseconds: 700), () {
      final camera = _camera;
      if (!mounted || camera == null || _busy || _shot != null) return;
      final sideways = switch (camera.value.deviceOrientation) {
        DeviceOrientation.landscapeLeft ||
        DeviceOrientation.landscapeRight => true,
        _ => false,
      };
      // У розділеному екрані вікно ширше за висоту й без повороту: його не чіпаємо.
      final display = View.of(context).display.size;
      if (sideways != display.width > display.height) {
        _release();
        _open();
      }
    });
  }

  void _release() {
    final camera = _camera;
    if (camera == null) return;
    setState(() {
      _camera = null;
      _torch = false;
      _focus = null;
      // Перерваний знімок може так і не завершитися.
      _busy = false;
    });
    _closing = camera.dispose().catchError((Object _) {});
  }

  /// Після невдалого відкриття на екрані зі знімком камери вже немає.
  void _retake() {
    setState(() => _shot = null);
    if (_camera == null) _open();
  }

  Future<void> _open() async {
    if (_leaving) return;
    if (_opening) {
      _resumedWhileOpening = true;
      return;
    }
    _opening = true;
    CameraController? controller;
    try {
      await _closing;
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        back,
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await controller.initialize();
      // Поки відкривалася (зокрема за вікном дозволу), екран закрили або
      // згорнули: після повернення відкриємо знову.
      if (!mounted || !_active) return await controller.dispose();
      setState(() => _camera = controller);
    } on Object catch (error) {
      _closing = controller?.dispose().catchError((Object _) {}) ?? _closing;
      // Збій у згорнутому застосунку — не вирок: після повернення спробуємо
      // ще. Відмову в дозволі повторно не питаємо.
      final denied =
          error is CameraException && error.code.startsWith('CameraAccess');
      if (!mounted || (!_active && !denied)) return;
      // Камера недоступна: екран закривається, далі працює системна камера.
      // Уже зроблений знімок не втрачаємо.
      if (_shot != null) return;
      _leaving = true;
      (denied ? widget.onDenied ?? widget.onUnavailable : widget.onUnavailable)
          ?.call();
      Navigator.pop(context);
    } finally {
      _opening = false;
      // Повернулися на екран, поки ця спроба ще завершувалася.
      if (_resumedWhileOpening) {
        _resumedWhileOpening = false;
        if (mounted && _active && _camera == null) _open();
      }
    }
  }

  Future<void> _shoot() async {
    final camera = _camera;
    if (camera == null || _busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final file = await camera.takePicture().timeout(_shotLimit);
      final original = await file.readAsBytes();
      unawaited(TempPhotos.discard([file]));
      final bytes = await shrinkPhoto(original);
      // Знімок готовий, навіть якщо камеру тим часом відпустило згортання.
      if (!mounted || _shot != null) return;
      setState(() => _shot = PickedPhoto(name: file.name, bytes: bytes));
    } on Object {
      // Камеру могли відібрати посеред знімка (згортання, дзвінок).
      if (mounted && _camera == camera) {
        setState(() => _message = S.shotFailed);
        // Завислий знімок плагін вважає незавершеним і нових не робить:
        // відкриваємо камеру заново.
        if (camera.value.isTakingPicture) {
          _release();
          _open();
        }
      }
    } finally {
      if (mounted && _camera == camera) setState(() => _busy = false);
    }
  }

  Future<void> _toggleTorch() async {
    final camera = _camera;
    if (camera == null) return;
    final on = !_torch;
    try {
      await camera.setFlashMode(on ? FlashMode.torch : FlashMode.auto);
      if (mounted && _camera == camera) setState(() => _torch = on);
    } on Object {
      if (mounted) setState(() => _message = S.torchFailed);
    }
  }

  Future<void> _focusAt(Offset point) async {
    final camera = _camera;
    if (camera == null) return;
    setState(() => _focus = point);
    try {
      if (camera.value.focusPointSupported) await camera.setFocusPoint(point);
      if (camera.value.exposurePointSupported) {
        await camera.setExposurePoint(point);
      }
    } on Object {
      // Фокус дотиком — зручність: без нього працює автоматичний.
    }
  }

  Widget _preview(CameraController camera) => Center(
    child: CameraPreview(
      camera,
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (details) => _focusAt(
            Offset(
              (details.localPosition.dx / box.maxWidth).clamp(0.0, 1.0),
              (details.localPosition.dy / box.maxHeight).clamp(0.0, 1.0),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_path case final path?)
                CustomPaint(
                  painter: OutlinePainter(path, turn: !widget.vehicle),
                ),
              if (_focus case final point?)
                Positioned(
                  left: point.dx * box.maxWidth - 28,
                  top: point.dy * box.maxHeight - 28,
                  child: const IgnorePointer(
                    child: Icon(
                      Icons.center_focus_weak,
                      size: 56,
                      color: Colors.amber,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _hint(String text, {bool live = false}) => Padding(
    padding: const EdgeInsets.all(8),
    child: Semantics(
      liveRegion: live,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    final shot = _shot;
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    final bounds = _path?.getBounds();
    final wide = bounds != null && bounds.width > bounds.height * 1.2;

    final frame = shot != null
        ? Center(
            child: Image.memory(
              shot.bytes,
              fit: BoxFit.contain,
              semanticLabel: widget.label,
            ),
          )
        : camera == null
        ? const Center(child: CircularProgressIndicator())
        : _preview(camera);

    final controls = shot != null
        ? [
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size(140, 52),
              ),
              onPressed: _retake,
              icon: const Icon(Icons.refresh),
              label: Text(S.retakeShot),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(140, 52)),
              onPressed: () => Navigator.pop(context, shot),
              icon: const Icon(Icons.check),
              label: Text(S.keepShot),
            ),
          ]
        : [
            IconButton(
              tooltip: _torch ? S.torchOff : S.torchOn,
              color: Colors.white,
              disabledColor: Colors.white38,
              onPressed: camera == null || _busy ? null : _toggleTorch,
              icon: Icon(_torch ? Icons.flashlight_off : Icons.flashlight_on),
            ),
            FloatingActionButton.large(
              onPressed: camera == null || _busy ? null : _shoot,
              tooltip: S.takeShot,
              child: _busy
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.photo_camera),
            ),
            // Врівноважує ліхтарик, щоб кнопка знімка була посередині.
            const SizedBox.square(dimension: 48),
          ];

    // Кнопки поза кадром: у портреті під ним, у ландшафті збоку.
    final panel = Padding(
      padding: const EdgeInsets.all(12),
      child: portrait
          ? Wrap(
              alignment: WrapAlignment.spaceEvenly,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: controls,
            )
          // У розділеному екрані кнопки можуть не вміститися по висоті.
          : Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 24,
                  children: controls,
                ),
              ),
            ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: ScreenTitle(widget.label)),
      body: SafeArea(
        child: Flex(
          direction: portrait ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                children: [
                  if (shot == null && widget.vehicle && portrait && wide)
                    _hint(S.rotatePhoneHint),
                  Expanded(child: frame),
                  if (_message case final message?) _hint(message, live: true),
                ],
              ),
            ),
            panel,
          ],
        ),
      ),
    );
  }
}
