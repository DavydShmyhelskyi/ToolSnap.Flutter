import 'package:material_ui/material_ui.dart';

import '../../data/models/detection_models.dart';
import '../core/widgets.dart';

/// Поки ШІ розпізнає: знімок, по якому рухається промінь, і що зараз відбувається.
class ScanView extends StatefulWidget {
  const ScanView({super.key, required this.photo, required this.stage});

  final PickedPhoto photo;

  /// Етап словами; його ж читає скрінрідер.
  final String stage;

  @override
  State<ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<ScanView>
    with SingleTickerProviderStateMixin {
  late final _beam = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // «Зменшити рух» у налаштуваннях телефона: промінь стоїть, етап видно з тексту.
    if (MediaQuery.disableAnimationsOf(context)) {
      _beam
        ..stop()
        ..value = 0.5;
    } else if (!_beam.isAnimating) {
      _beam.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _beam.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 300,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    widget.photo.bytes,
                    fit: BoxFit.cover,
                    cacheWidth: decodeWidth(
                      context,
                      MediaQuery.sizeOf(context).width,
                    ),
                  ),
                  const ColoredBox(color: Color(0x4D000000)),
                  AnimatedBuilder(
                    animation: _beam,
                    builder: (context, _) => CustomPaint(
                      painter: _BeamPainter(
                        _beam.value,
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(
            widget.stage,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}

class _BeamPainter extends CustomPainter {
  const _BeamPainter(this.value, this.color);

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = (Offset.zero & size).deflate(20);
    final corner = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final (point, dx, dy) in [
      (frame.topLeft, 1, 1),
      (frame.topRight, -1, 1),
      (frame.bottomLeft, 1, -1),
      (frame.bottomRight, -1, -1),
    ]) {
      canvas
        ..drawLine(point, point + Offset(28.0 * dx, 0), corner)
        ..drawLine(point, point + Offset(0, 28.0 * dy), corner);
    }
    final y = frame.top + frame.height * value;
    final glow = Rect.fromLTRB(frame.left, y - 36, frame.right, y + 36);
    canvas
      ..drawRect(
        glow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0),
              color.withValues(alpha: 0.45),
              color.withValues(alpha: 0),
            ],
          ).createShader(glow),
      )
      ..drawLine(
        Offset(frame.left, y),
        Offset(frame.right, y),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_BeamPainter old) =>
      old.value != value || old.color != color;
}
