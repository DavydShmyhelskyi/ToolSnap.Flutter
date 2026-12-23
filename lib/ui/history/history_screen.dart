import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/reload_on_sync.dart';
import '../core/notification_bell.dart';
import '../core/widgets.dart';
import 'history_view_model.dart';
import '../core/section_tabs.dart';
import '../../routing/routes.dart';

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
        title: ScreenTitle(S.menuHistory),
        actions: const [NotificationBell()],
        bottom: const SectionTabs(current: Routes.history),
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
            child: _HistoryList(items: _viewModel.items, colors: colors),
          ),
        ),
      ),
    );
  }
}

/// Історія днями (заголовок дати) і порціями по [pageSize]: будуються лише видимі рядки,
/// тож і 2000 записів гортаються плавно (docs/ui-ux.md, В4).
class _HistoryList extends StatefulWidget {
  const _HistoryList({required this.items, required this.colors});

  static const pageSize = 100;

  final List<HistoryItem> items;
  final ColorScheme colors;

  @override
  State<_HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<_HistoryList> {
  int _shown = _HistoryList.pageSize;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) {
      return ListView(children: [EmptyListMessage(S.noHistory)]);
    }

    final visible = items.take(_shown).toList();
    // Рядки: заголовок дня перед першим записом цього дня, далі записи.
    final rows = <Object>[];
    String? day;
    for (final item in visible) {
      final date = formatDate(item.at);
      if (date != day) {
        rows.add(date);
        day = date;
      }
      rows.add(item);
    }
    final left = items.length - visible.length;

    return ListView.builder(
      itemCount: rows.length + (left > 0 ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == rows.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton(
              onPressed: () => setState(() => _shown += _HistoryList.pageSize),
              child: Text(S.historyShowMore(left)),
            ),
          );
        }
        return switch (rows[index]) {
          final String date => Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: Text(date, style: Theme.of(context).textTheme.titleSmall),
            ),
          ),
          final HistoryItem item => HistoryTile(item),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}

/// Одна подія: значок, що сталося, з чим і коли.
class HistoryTile extends StatelessWidget {
  const HistoryTile(this.item, {super.key});

  final HistoryItem item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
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
        HistoryKind.cancelled => Icon(
          Icons.cancel_outlined,
          color: colors.outline,
        ),
        HistoryKind.sent => Icon(Icons.call_made, color: colors.tertiary),
        HistoryKind.received => Icon(
          Icons.call_received,
          color: colors.tertiary,
        ),
      },
      title: Text(switch (item.kind) {
        HistoryKind.took when item.vehicle => S.historyVehicleTook,
        HistoryKind.returned when item.vehicle => S.historyVehicleReturned,
        HistoryKind.sent when item.vehicle => S.historyVehicleSent,
        HistoryKind.received when item.vehicle => S.historyVehicleReceived,
        HistoryKind.took => S.historyTook,
        HistoryKind.returned when item.damaged => S.historyReturnedDamaged,
        HistoryKind.returned => S.historyReturned,
        HistoryKind.cancelled => S.historyCancelled,
        HistoryKind.sent => S.historySent,
        HistoryKind.received => S.historyReceived,
      }),
      subtitle: Text(
        [
          item.label,
          if (item.damageNote case final note?)
            item.kind == HistoryKind.cancelled
                ? S.cancelReasonLine(note)
                : S.damageLine(note),
          formatDateTime(item.at),
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: switch (item.status) {
        final status? => TransferStatusChip(status),
        null => null,
      },
    );
  }
}
