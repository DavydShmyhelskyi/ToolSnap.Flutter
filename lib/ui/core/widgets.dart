import 'dart:typed_data';

import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/transfer_models.dart';
import '../../data/sync/sync_service.dart';
import 'theme.dart';
import 'tones.dart';

/// Тіло екрана зі списком: індикатор, помилка з повтором або вміст
/// з оновленням потягуванням.
class AsyncBody extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.child,
  });

  final bool loading;
  final String? error;

  /// Перечитує екран; перед цим тіло саме запускає синхронізацію.
  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sync = context.read<SyncService>();
    Future<void> refresh() async {
      await sync.sync();
      await onRefresh();
    }

    // Плейсхолдери на місці рядків, а не кружечок: видно, що буде список (U5).
    if (loading) return const ListSkeleton();
    if (error case final message?) {
      return ErrorMessage(message, onRetry: refresh);
    }
    return RefreshIndicator(onRefresh: refresh, child: child);
  }
}

/// Мініатюра фото інструменту або значок-заглушка.
class ToolThumbnail extends StatelessWidget {
  const ToolThumbnail({super.key, required this.photo, this.size = 56});

  final Uint8List? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: size,
        child: switch (photo) {
          // Декодуємо лише до розміру плитки, а не повне фото 1600 px (В5).
          final bytes? => Image.memory(
            bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            cacheWidth: decodeWidth(context, size),
          ),
          null => ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Icon(Icons.handyman_outlined, size: size / 2),
          ),
        },
      ),
    );
  }
}

/// Вміст картки на кольоровому фоні: текст і піктограми одного кольору [color], який
/// читається саме на цьому фоні. Стилі для вмісту беруться з [tintedTheme].
class OnTint extends StatelessWidget {
  const OnTint({super.key, required this.color, required this.child});

  /// `null` — фон звичайний, нічого не змінюємо.
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) => color == null
      ? child
      : Theme(
          data: tintedTheme(Theme.of(context), color),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: color),
            child: IconTheme.merge(
              data: IconThemeData(color: color),
              child: child,
            ),
          ),
        );
}

/// Тема, у якій усі стилі тексту й текстові кнопки мають колір [on].
ThemeData tintedTheme(ThemeData theme, Color? on) => on == null
    ? theme
    : theme.copyWith(
        textTheme: theme.textTheme.apply(bodyColor: on, displayColor: on),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: on),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: on,
            side: BorderSide(color: on),
          ),
        ),
      );

/// Кольорова позначка статусу передачі.
class TransferStatusChip extends StatelessWidget {
  const TransferStatusChip(this.status, {super.key});

  final TransferStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return switch (status) {
      TransferStatus.pending => StatusChip.waiting(S.statusPending, colors),
      TransferStatus.accepted => StatusChip.good(S.statusAccepted, colors),
      TransferStatus.rejected => StatusChip.bad(S.statusRejected, colors),
      TransferStatus.cancelled => StatusChip.plain(S.statusCancelled, colors),
      TransferStatus.unknown => StatusChip.plain(S.statusUnknown, colors),
    };
  }
}

/// Позначка статусу: однакова для передач, заправок і звітів.
class StatusChip extends StatelessWidget {
  const StatusChip(
    this.label, {
    super.key,
    required this.background,
    required this.foreground,
  });

  /// Чекає на когось.
  StatusChip.waiting(this.label, ColorScheme colors, {super.key})
    : background = colors.tertiaryContainer,
      foreground = colors.onTertiaryContainer;

  /// Прийнято.
  StatusChip.good(this.label, ColorScheme colors, {super.key})
    : background = _good(colors).$1,
      foreground = _good(colors).$2;

  /// Відхилено.
  StatusChip.bad(this.label, ColorScheme colors, {super.key})
    : background = colors.errorContainer,
      foreground = colors.onErrorContainer;

  /// Без оцінки.
  StatusChip.plain(this.label, ColorScheme colors, {super.key})
    : background = colors.surfaceContainerHighest,
      foreground = colors.onSurfaceVariant;

  /// Відтінок трохи наближається до вибраного кольору, але «Очікує» не стає схожим на
  /// «Відхилено»: межі зсуву — у [Tone].
  static (Color, Color) _good(ColorScheme colors) =>
      Tone.good.of(colors.primary, dark: colors.brightness == Brightness.dark);

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: foreground),
    ),
  );
}

/// Знімок у формі з кнопкою «Прибрати».
class PhotoTile extends StatelessWidget {
  const PhotoTile({super.key, required this.bytes, required this.onRemove});

  final Uint8List bytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          bytes,
          width: 88,
          height: 88,
          fit: BoxFit.cover,
          cacheWidth: decodeWidth(context, 118),
        ),
      ),
      Positioned(
        right: 0,
        top: 0,
        child: IconButton.filledTonal(
          tooltip: S.removePhoto,
          visualDensity: VisualDensity.compact,
          iconSize: 16,
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ),
    ],
  );
}

/// Порожній стан усередині прокручуваного списку
/// (щоб працювало оновлення потягуванням).
class EmptyListMessage extends StatelessWidget {
  const EmptyListMessage(
    this.text, {
    super.key,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String text;
  final IconData icon;

  /// Що можна зробити далі (наприклад, «Взяти інструмент»); без нього — лише текст.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Значок лише прикрашає: зміст несе текст.
        ExcludeSemantics(
          child: Icon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center),
        if (actionLabel case final label? when onAction != null) ...[
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onAction, child: Text(label)),
        ],
      ],
    ),
  );
}

/// Картка зі смужкою стану зліва: прострочене видно, а текст лишається на звичайному тлі.
class StripeCard extends StatelessWidget {
  const StripeCard({super.key, this.stripe, this.onTap, required this.child});

  /// `null` — звичайна картка без смужки.
  final Color? stripe;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: stripe == null
              ? null
              : BorderDirectional(start: BorderSide(color: stripe!, width: 5)),
        ),
        child: child,
      ),
    ),
  );
}

/// Позначка стану: «Прострочено», «Скоро термін».
class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key, required this.alert});

  final String text;

  /// `true` — уже погано, `false` — лише попередження.
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: alert ? colors.errorContainer : colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: alert ? colors.onErrorContainer : colors.onTertiaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Дві рівноцінні відповіді поруч («Відхилити» й «Прийняти»); з великим шрифтом — стовпчиком.
class ActionPair extends StatelessWidget {
  const ActionPair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) > 13.5
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 8), second],
        )
      : Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 8),
            Expanded(child: second),
          ],
        );
}

/// Ширина декодування фото для показу в [logicalWidth] логічних пікселів (з урахуванням
/// щільності екрана): мініатюра не тримає в пам'яті повне фото (docs/ui-ux.md, В5).
int decodeWidth(BuildContext context, double logicalWidth) =>
    (logicalWidth * MediaQuery.devicePixelRatioOf(context)).ceil();

/// Плейсхолдери рядків списку під час завантаження (docs/ui-ux.md, U5). Для скрінрідера —
/// одне «Завантаження…», а не порожні рядки.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );

    return Semantics(
      label: S.loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rows,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(index.isEven ? 0.7 : 0.55, 14),
                      const SizedBox(height: 8),
                      bar(index.isEven ? 0.4 : 0.5, 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Спільний стан помилки: що сталося й «Повторити» (docs/ui-ux.md, правило 2).
class ErrorMessage extends StatelessWidget {
  const ErrorMessage(this.message, {super.key, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: Text(S.retry)),
        ],
      ),
    ),
  );
}

/// Відмову в дозволі можна виправити лише в налаштуваннях телефона: ведемо просто туди.
class OpenSettingsButton extends StatelessWidget {
  const OpenSettingsButton({super.key});

  @visibleForTesting
  static Future<bool> Function() open = Geolocator.openAppSettings;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: open,
    icon: const Icon(Icons.settings_outlined),
    label: Text(S.openAppSettings),
  );
}

/// Підпис поля: з великим шрифтом зменшується, щоб не обрізатися.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, style: style),
  );
}

/// Назва екрана: довга переходить на другий рядок і зменшується щонайбільше на чверть,
/// тож лишається читабельною на малому екрані й з великим шрифтом.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Шапка висоти назви не обмежує: без цього три рядки обрізалися б.
    builder: (context, constraints) => SizedBox(
      height: kToolbarHeight - 6,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 1.35),
          child: Text(
            text,
            maxLines: 3,
            softWrap: true,
            style: const TextStyle(height: 1.15),
          ),
        ),
      ),
    ),
  );
}

/// Знак ToolSnap: білий силует інструмента на помаранчевому.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF97316), AppTheme.brand],
        ),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      clipBehavior: Clip.antiAlias,
      // Силует займає середину піктограми: збільшуємо його до країв знака.
      child: Transform.scale(
        scale: 1.45,
        child: Image.asset(
          'assets/icon/icon_foreground.png',
          cacheWidth: decodeWidth(context, size * 1.45),
        ),
      ),
    ),
  );
}
