import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/reload_on_sync.dart';
import '../core/notification_bell.dart';
import '../core/widgets.dart';
import 'history_view_model.dart';

/// Стрічка дій користувача: взяв, повернув, передав, отримав.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final HistoryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HistoryViewModel(
      auth: context.read(),
      tools: context.read(),
      transfers: context.read(),
      catalog: context.read(),
      vehicles: context.read(),
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(S.menuHistory),
        actions: const [NotificationBell()],
      ),
      drawer: const AppDrawer(),
      body: ReloadOnSync(
        onChanged: _viewModel.load,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => AsyncBody(
            loading: _viewModel.loading,
            error: _viewModel.error,
            onRefresh: _viewModel.load,
            child: ListView(
              children: [
                if (_viewModel.items.isEmpty)
                  const EmptyListMessage(S.noHistory),
                for (final item in _viewModel.items)
                  ListTile(
                    leading: switch (item.kind) {
                      _ when item.vehicle => Icon(
                        Icons.local_shipping_outlined,
                        color: colors.primary,
                      ),
                      HistoryKind.took => Icon(
                        Icons.arrow_circle_down,
                        color: colors.primary,
                      ),
                      HistoryKind.returned when item.damaged => Icon(
                        Icons.report_problem_outlined,
                        color: colors.error,
                      ),
                      HistoryKind.returned => Icon(
                        Icons.arrow_circle_up,
                        color: colors.secondary,
                      ),
                      HistoryKind.sent => Icon(
                        Icons.call_made,
                        color: colors.tertiary,
                      ),
                      HistoryKind.received => Icon(
                        Icons.call_received,
                        color: colors.tertiary,
                      ),
                    },
                    title: Text(switch (item.kind) {
                      HistoryKind.took when item.vehicle =>
                        S.historyVehicleTook,
                      HistoryKind.returned when item.vehicle =>
                        S.historyVehicleReturned,
                      HistoryKind.sent when item.vehicle =>
                        S.historyVehicleSent,
                      HistoryKind.received when item.vehicle =>
                        S.historyVehicleReceived,
                      HistoryKind.took => S.historyTook,
                      HistoryKind.returned when item.damaged =>
                        S.historyReturnedDamaged,
                      HistoryKind.returned => S.historyReturned,
                      HistoryKind.sent => S.historySent,
                      HistoryKind.received => S.historyReceived,
                    }),
                    subtitle: Text(
                      [
                        item.label,
                        if (item.damageNote case final note?)
                          S.damageLine(note),
                        formatDateTime(item.at),
                      ].join('\n'),
                    ),
                    isThreeLine: true,
                    trailing: switch (item.status) {
                      final status? => TransferStatusChip(status),
                      null => null,
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
