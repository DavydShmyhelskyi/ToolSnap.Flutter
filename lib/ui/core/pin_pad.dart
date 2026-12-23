import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import '../../data/services/app_lock_service.dart';

/// Цифрова клавіатура для PIN-коду з кружечками-індикаторами.
/// Системна клавіатура не використовується.
///
/// Викликає [onCompleted], щойно введено всі цифри. Зміна [resetToken]
/// очищає поле; зміна [errorCount] ще й коротко «трусить» індикатори.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onCompleted,
    this.resetToken = 0,
    this.errorCount = 0,
    this.enabled = true,
    this.extraAction,
    this.header = const [],
    this.footer = const [],
  });

  final ValueChanged<String> onCompleted;
  final int resetToken;
  final int errorCount;
  final bool enabled;

  /// Додаткова кнопка ліворуч від нуля (наприклад, біометрія).
  final Widget? extraAction;

  /// Написи над кружечками й під клавіатурою. У низькому ландшафті вони стають ліворуч від
  /// клавіатури, щоб усі цифри вміщалися без прокрутки.
  final List<Widget> header;
  final List<Widget> footer;

  /// Малий екран: логотип і відступи поступаються місцем цифрам.
  static bool compact(BuildContext context) =>
      !sideBySide(context) && MediaQuery.sizeOf(context).height < 640;

  static bool sideBySide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.height < 500 && size.width > size.height;
  }

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  String _digits = '';

  @override
  void didUpdateWidget(PinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) _digits = '';
    if (oldWidget.errorCount != widget.errorCount) {
      _digits = '';
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _add(String digit) {
    if (!widget.enabled || _digits.length >= AppLockService.pinLength) return;
    setState(() => _digits += digit);
    if (_digits.length == AppLockService.pinLength) {
      widget.onCompleted(_digits);
    }
  }

  void _backspace() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final side = PinPad.sideBySide(context);
    final size = side
        ? ((MediaQuery.sizeOf(context).height -
                      MediaQuery.viewPaddingOf(context).vertical -
                      88) /
                  4)
              .clamp(48.0, 84.0)
        : PinPad.compact(context)
        ? ((MediaQuery.sizeOf(context).height -
                      MediaQuery.viewPaddingOf(context).vertical -
                      264) /
                  4)
              .clamp(52.0, 84.0)
        : 84.0;

    Widget key(String digit) => _Key(
      size: size,
      key: ValueKey('pin-$digit'),
      onPressed: widget.enabled ? () => _add(digit) : null,
      child: Text(digit, style: Theme.of(context).textTheme.headlineSmall),
    );

    final info = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...widget.header,
        AnimatedBuilder(
          animation: _shake,
          // Три затухаючі коливання ліворуч-праворуч.
          builder: (context, child) => Transform.translate(
            offset: Offset(
              sin(_shake.value * pi * 6) * 12 * (1 - _shake.value),
              0,
            ),
            child: child,
          ),
          child: Semantics(
            label: S.pinEntered(_digits.length, AppLockService.pinLength),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < AppLockService.pinLength; i++)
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
        ),
        if (side) ...widget.footer,
      ],
    );
    final keys = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in const ['123', '456', '789'])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final digit in row.split('')) key(digit)],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: size, child: widget.extraAction),
            key('0'),
            _Key(
              size: size,
              key: const ValueKey('pin-backspace'),
              onPressed: widget.enabled ? _backspace : null,
              tooltip: S.pinBackspace,
              child: const Icon(Icons.backspace_outlined),
            ),
          ],
        ),
      ],
    );
    return side
        ? Row(
            children: [
              Expanded(child: info),
              const SizedBox(width: 24),
              keys,
            ],
          )
        : Column(
            children: [
              info,
              SizedBox(height: PinPad.compact(context) ? 16 : 32),
              keys,
              ...widget.footer,
            ],
          );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    super.key,
    required this.size,
    required this.onPressed,
    required this.child,
    this.tooltip,
  });

  final double size;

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
