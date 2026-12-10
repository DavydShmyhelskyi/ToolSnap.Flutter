import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/transfer_models.dart';
import '../../data/sync/sync_service.dart';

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

    if (loading) return const Center(child: CircularProgressIndicator());
    if (error case final message?) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: refresh, child: const Text(S.retry)),
            ],
          ),
        ),
      );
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

/// Кольорова позначка статусу передачі.
class TransferStatusChip extends StatelessWidget {
  const TransferStatusChip(this.status, {super.key});

  final TransferStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (label, background, foreground) = switch (status) {
      TransferStatus.pending => (
        S.statusPending,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      TransferStatus.accepted => (
        S.statusAccepted,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      TransferStatus.rejected => (
        S.statusRejected,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      TransferStatus.cancelled => (
        S.statusCancelled,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      TransferStatus.unknown => (
        S.statusUnknown,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
    };
    return Container(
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

/// Ширина декодування фото для показу в [logicalWidth] логічних пікселів (з урахуванням
/// щільності екрана): мініатюра не тримає в пам'яті повне фото (docs/ui-ux.md, В5).
int decodeWidth(BuildContext context, double logicalWidth) =>
    (logicalWidth * MediaQuery.devicePixelRatioOf(context)).ceil();
