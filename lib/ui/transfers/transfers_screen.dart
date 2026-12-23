import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/damage_repository.dart';
import '../damage/report_screen.dart';
import '../core/evidence.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/models/damage_models.dart';
import '../../data/models/transfer_models.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/reload_on_sync.dart';
import '../core/notification_bell.dart';
import '../core/widgets.dart';
import 'transfers_view_model.dart';
import '../core/section_tabs.dart';
import '../../routing/routes.dart';

/// Вхідні запити на передачу та власні надіслані запити.
class TransfersScreen extends StatefulWidget {
  const TransfersScreen({super.key});

  @override
  State<TransfersScreen> createState() => _TransfersScreenState();
}

class _TransfersScreenState extends State<TransfersScreen> {
  late final TransfersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TransfersViewModel(
      auth: context.read(),
      transfers: context.read(),
      users: context.read(),
      tools: context.read(),
      catalog: context.read(),
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await action();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Прийняти інструмент — лише з фото.
  Future<void> _accept(TransfersViewModel vm, TransferItem item) async {
    final toolId = item.transfer.toolId;
    if (toolId != null && !await confirmDamaged(context, toolId: toolId)) {
      return;
    }
    if (!mounted) return;
    final outline = context.read<DamageRepository>().contours.tool(
      item.toolTypeId,
    );
    final evidence = await showEvidenceDialog(
      context,
      draftKey: 'accept:${item.transfer.id}',
      route: Routes.transfers,
      slots: toolSlots,
      outlines: {'photo': outline?.path ?? genericToolOutline},
      report: toolId == null
          ? null
          : DamageTarget(
              title: item.toolLabel,
              stage: 'accept',
              toolId: toolId,
            ),
    );
    if (evidence != null) await _run(() => vm.accept(item, evidence));
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(S.menuTransfers),
        actions: const [NotificationBell()],
        bottom: const SectionTabs(current: Routes.transfers),
      ),
      drawer: const AppDrawer(),
      body: ReloadOnSync(
        onChanged: _viewModel.load,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final vm = _viewModel;
            return AsyncBody(
              loading: vm.loading,
              error: vm.error,
              onRefresh: vm.load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(S.incoming, style: titleStyle),
                  if (vm.incoming.isEmpty) EmptyListMessage(S.noIncoming),
                  for (final item in vm.incoming)
                    _TransferCard(
                      item: item,
                      userLine: S.fromUser(item.otherUserName),
                      actions: [
                        OutlinedButton(
                          onPressed: vm.busyId == null
                              ? () => _run(() => vm.reject(item))
                              : null,
                          child: Text(S.reject),
                        ),
                        FilledButton(
                          onPressed:
                              vm.busyId == null &&
                                  context
                                      .watch<SubscriptionRepository>()
                                      .canCreate
                              ? () => _accept(vm, item)
                              : null,
                          child: Text(S.accept),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  Text(S.outgoing, style: titleStyle),
                  if (vm.outgoing.isEmpty) EmptyListMessage(S.noOutgoing),
                  for (final item in vm.outgoing)
                    _TransferCard(
                      item: item,
                      userLine: S.toUser(item.otherUserName),
                      actions: [
                        if (item.transfer.status == TransferStatus.pending)
                          TextButton(
                            onPressed: vm.busyId == null
                                ? () => _run(() => vm.cancel(item))
                                : null,
                            child: Text(S.cancelTransfer),
                          ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TransferCard extends StatelessWidget {
  const _TransferCard({
    required this.item,
    required this.userLine,
    required this.actions,
  });

  final TransferItem item;
  final String userLine;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ToolThumbnail(photo: item.photo),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.toolLabel, style: theme.textTheme.titleSmall),
                      Text(userLine),
                      Text(
                        formatDateTime(item.transfer.initiatedAt),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TransferStatusChip(item.transfer.status),
              ],
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: switch (actions) {
                  [final no, final yes] => ActionPair(first: no, second: yes),
                  _ => Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: actions.single,
                  ),
                },
              ),
          ],
        ),
      ),
    );
  }
}
