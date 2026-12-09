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
          ? TextButton(
              onPressed: () => store.dismiss(action.id),
              child: const Text(S.queueDismiss),
            )
          : null,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(S.menuQueue),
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
            if (actions.isEmpty) const EmptyListMessage(S.queueEmpty),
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
