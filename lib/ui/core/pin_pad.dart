import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import '../../data/services/pin_service.dart';

/// Цифрова клавіатура для PIN-коду з індикатором введених цифр.
///
/// Викликає [onCompleted], щойно введено всі цифри. Щоб очистити поле
/// (наприклад, після помилки), батьківський віджет змінює [resetToken].
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onCompleted,
    this.resetToken = 0,
    this.enabled = true,
    this.extraAction,
  });

  final ValueChanged<String> onCompleted;
  final int resetToken;
  final bool enabled;

  /// Додаткова кнопка ліворуч від нуля (наприклад, біометрія).
  final Widget? extraAction;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _digits = '';

  @override
  void didUpdateWidget(PinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) _digits = '';
  }

  void _add(String digit) {
    if (!widget.enabled || _digits.length >= PinService.length) return;
    setState(() => _digits += digit);
    if (_digits.length == PinService.length) widget.onCompleted(_digits);
  }

  void _backspace() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Widget key(String digit) => _Key(
      key: ValueKey('pin-$digit'),
      onPressed: widget.enabled ? () => _add(digit) : null,
      child: Text(digit, style: Theme.of(context).textTheme.headlineSmall),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: S.pinEntered(_digits.length, PinService.length),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < PinService.length; i++)
                Container(
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _digits.length ? colors.primary : null,
                    border: Border.all(color: colors.outline),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        for (final row in const ['123', '456', '789'])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final digit in row.split('')) key(digit)],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: _Key.size, child: widget.extraAction),
            key('0'),
            _Key(
              key: const ValueKey('pin-backspace'),
              onPressed: widget.enabled ? _backspace : null,
              tooltip: S.pinBackspace,
              child: const Icon(Icons.backspace_outlined),
            ),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
  });

  static const size = 84.0;

  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton.filledTonal(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: child,
      ),
    ),
  );
}
