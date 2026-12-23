import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/sync/local_store.dart';
import '../../data/sync/pending_action.dart';
import '../../data/sync/sync_service.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/widgets.dart';

/// Черга дій телефона: невідправлені та ті, що сервер не прийняв.
class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  /// Разом із дією зникають її фото й текст, тож перепитуємо.
  Future<void> _dismiss(
    BuildContext context,
    LocalStore store,
    PendingAction action,
  ) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.queueDismissTitle),
        content: Text(S.queueDismissText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.queueDismiss),
          ),
        ],
      ),
    );
    if (sure ?? false) store.dismiss(action.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LocalStore>();
    final sync = context.watch<SyncService>();
    final actions = store.actions;
    final pending = [
      for (final a in actions)
        if (!a.failed) a,
    ];
    final failed = [
      for (final a in actions)
        if (a.failed) a,
    ];
    final theme = Theme.of(context);

    Widget tile(PendingAction action) => ListTile(
      leading: Icon(
        action.failed ? Icons.error_outline : Icons.schedule,
        color: action.failed ? theme.colorScheme.error : null,
      ),
      title: Text(action.label),
      subtitle: Text(
        [
          formatDateTime(action.occurredAt),
          if (action.failed) SyncService.explain(action),
        ].join('\n'),
      ),
      trailing: action.failed
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (action.resendable)
                  IconButton(
                    tooltip: S.queueResend,
                    onPressed: () {
                      store.requeue(action.id);
                      sync.sync();
                    },
                    icon: const Icon(Icons.refresh),
                  ),
                TextButton(
                  onPressed: () => _dismiss(context, store, action),
                  child: Text(S.queueDismiss),
                ),
              ],
            )
          : null,
    );

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(S.menuQueue),
        actions: [
          IconButton(
            tooltip: S.queueSync,
            onPressed: sync.syncing ? null : sync.sync,
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: sync.sync,
        child: ListView(
          children: [
            if (sync.syncing) const LinearProgressIndicator(),
            if (sync.lastSyncAt case final at?)
              ListTile(
                dense: true,
                title: Text(S.queueSyncedAt(formatDateTime(at))),
              ),
            if (actions.isEmpty) EmptyListMessage(S.queueEmpty),
            if (pending.isNotEmpty) ...[
              ListTile(
                title: Text(S.queuePending, style: theme.textTheme.titleSmall),
              ),
              for (final action in pending) tile(action),
            ],
            if (failed.isNotEmpty) ...[
              ListTile(
                title: Text(S.queueFailed, style: theme.textTheme.titleSmall),
              ),
              for (final action in failed) tile(action),
            ],
          ],
        ),
      ),
    );
  }
}
