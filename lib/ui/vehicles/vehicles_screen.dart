import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/damage_repository.dart';
import '../damage/report_screen.dart';
import '../core/evidence.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/models/detection_models.dart';
import '../../data/models/transfer_models.dart';
import '../../data/models/vehicle_models.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/app_drawer.dart';
import '../core/reload_on_sync.dart';
import '../core/notification_bell.dart';
import '../core/section_tabs.dart';
import '../core/widgets.dart';
import 'vehicles_view_model.dart';

/// Модуль транспорту для працівника: «Мій транспорт», передачі, заправки.
class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  late final VehiclesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VehiclesViewModel(
      auth: context.read(),
      vehicles: context.read(),
      users: context.read(),
      locations: context.read(),
      geolocation: context.read(),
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

  Future<void> _acceptVehicle(
    VehiclesViewModel vm,
    VehicleTransferItem item,
  ) async {
    final vehicleId = item.transfer.vehicleId;
    if (vehicleId != null &&
        !await confirmDamaged(context, vehicleId: vehicleId)) {
      return;
    }
    if (!mounted) return;
    final setup = vehicleId == null
        ? null
        : context.read<DamageRepository>().vehiclePhotos(vehicleId);
    final evidence = await showEvidenceDialog(
      context,
      draftKey: 'accept:${item.transfer.id}',
      route: Routes.vehicles,
      slots: vehicleSlots(counter: item.counter, sides: setup?.sides),
      outlines: setup?.outlines ?? const {},
      askUsage: item.counter,
      report: vehicleId == null
          ? null
          : DamageTarget(
              title: item.vehicleLabel,
              stage: 'accept',
              vehicleId: vehicleId,
            ),
    );
    if (evidence != null) await _run(() => vm.accept(item, evidence));
  }

  /// Відкриває екран і після повернення оновлює списки.
  Future<void> _open(String route, {Object? extra}) async {
    await context.push(route, extra: extra);
    await _viewModel.load();
  }

  bool _returning = false;

  /// Місце шукаємо кілька секунд: другий дотик не повинен відкрити друге вікно.
  Future<void> _return(MyVehicleItem item) async {
    if (_returning) return;
    _returning = true;
    try {
      await _returnTo(item);
    } finally {
      _returning = false;
    }
  }

  Future<void> _returnTo(MyVehicleItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final choice = await _viewModel.locationChoice();
    if (!mounted) return;
    switch (choice) {
      case Err(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
      case Ok(:final value):
        final location = await showDialog<Location>(
          context: context,
          builder: (context) => _PickDialog<Location>(
            title: S.vehicleReturnWhere,
            options: value.locations,
            // Найближчу локацію пропонуємо першою і підписуємо.
            label: (l) => l.id == value.nearest?.id
                ? '${l.name} ${S.nearestMark}'
                : l.name,
            emptyText: S.mapNoLocations,
          ),
        );
        if (location != null && mounted) {
          final setup = context.read<DamageRepository>().vehiclePhotos(
            item.vehicle.id,
          );
          final evidence = await showEvidenceDialog(
            context,
            draftKey: 'return:${item.vehicle.id}',
            route: Routes.vehicles,
            slots: vehicleSlots(counter: item.counter, sides: setup.sides),
            outlines: setup.outlines,
            askUsage: item.counter,
            report: DamageTarget(
              title: item.title,
              stage: 'return',
              vehicleId: item.vehicle.id,
            ),
          );
          if (evidence != null) {
            await _run(
              () => _viewModel.returnVehicle(item, location, evidence),
            );
          }
        }
    }
  }

  Future<void> _transfer(MyVehicleItem item) async {
    final recipient = await showDialog<AppUser>(
      context: context,
      builder: (context) => _PickDialog<AppUser>(
        title: S.chooseRecipient,
        options: _viewModel.recipients,
        label: (u) => u.fullName,
        emptyText: S.noRecipients,
      ),
    );
    if (recipient != null) {
      await _run(() => _viewModel.transfer(item, recipient));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Три вкладки на вузькому екрані чи з великим шрифтом прокручуються, а не дрібнішають.
    final scrollTabs =
        largeText(context) || MediaQuery.sizeOf(context).width < 360;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: ScreenTitle(S.menuVehicles),
          actions: const [NotificationBell()],
          // З великим шрифтом вкладки прокручуються, а не обрізаються.
          bottom: TabBar(
            isScrollable: scrollTabs,
            labelPadding: const EdgeInsets.symmetric(horizontal: 12),
            tabAlignment: scrollTabs ? TabAlignment.start : null,
            tabs: [
              // Довгий підпис трохи зменшується, а не обрізається.
              Tab(child: FieldLabel(S.vehiclesMine)),
              Tab(child: FieldLabel(S.menuTransfers)),
              Tab(child: FieldLabel(S.fuelLogs)),
            ],
          ),
        ),
        drawer: const AppDrawer(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: context.watch<SubscriptionRepository>().canCreate
              ? () => _open(Routes.vehicleSearch)
              : null,
          icon: const Icon(Icons.search),
          label: Text(S.vehicleTake),
        ),
        body: ReloadOnSync(
          onChanged: _viewModel.load,
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final vm = _viewModel;
              final canCreate = context
                  .watch<SubscriptionRepository>()
                  .canCreate;
              Widget tab(List<Widget> children) => AsyncBody(
                loading: vm.loading,
                error: vm.error,
                onRefresh: vm.load,
                child: ListView(
                  // Нижній відступ, щоб кнопка «Взяти» не закривала картки.
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: children,
                ),
              );

              return TabBarView(
                children: [
                  tab([
                    if (vm.mine.isEmpty) EmptyListMessage(S.noVehicles),
                    for (final item in vm.mine)
                      _VehicleCard(
                        item: item,
                        enabled: !vm.busy,
                        canTransfer: canCreate,
                        onReturn: () => _return(item),
                        onTransfer: () => _transfer(item),
                        onFuel: () => _open(Routes.fuelLog, extra: item),
                      ),
                  ]),
                  tab([
                    Text(
                      S.incoming,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (vm.incoming.isEmpty) EmptyListMessage(S.noIncoming),
                    for (final item in vm.incoming)
                      _TransferCard(
                        item: item,
                        userLine: S.fromUser(item.otherUserName),
                        actions: [
                          OutlinedButton(
                            onPressed: vm.busy
                                ? null
                                : () => _run(() => vm.reject(item)),
                            child: Text(S.reject),
                          ),
                          FilledButton(
                            onPressed: vm.busy || !canCreate
                                ? null
                                : () => _acceptVehicle(vm, item),
                            child: Text(S.accept),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    Text(
                      S.outgoing,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (vm.outgoing.isEmpty) EmptyListMessage(S.noOutgoing),
                    for (final item in vm.outgoing)
                      _TransferCard(
                        item: item,
                        userLine: S.toUser(item.otherUserName),
                        actions: [
                          if (item.transfer.status == TransferStatus.pending)
                            TextButton(
                              onPressed: vm.busy
                                  ? null
                                  : () => _run(() => vm.cancel(item)),
                              child: Text(S.cancelTransfer),
                            ),
                        ],
                      ),
                  ]),
                  tab([
                    if (vm.fuelLogs.isEmpty) EmptyListMessage(S.noFuelLogs),
                    for (final item in vm.fuelLogs) _FuelLogTile(item: item),
                  ]),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.item,
    required this.enabled,
    required this.canTransfer,
    required this.onReturn,
    required this.onTransfer,
    required this.onFuel,
  });

  final MyVehicleItem item;
  final bool enabled;
  final bool canTransfer;
  final VoidCallback onReturn;
  final VoidCallback onTransfer;
  final VoidCallback onFuel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final overdue = item.assignment.isOverdue;
    final theme = Theme.of(context);
    final due = item.assignment.dueAt;

    return StripeCard(
      stripe: overdue ? colors.error : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ToolThumbnail(photo: item.photo, size: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: theme.textTheme.titleMedium),
                      Text(item.category),
                      Text(item.plate, style: theme.textTheme.titleSmall),
                      if (due != null)
                        Text(
                          S.dueAt(formatDateTime(due)),
                          style: theme.textTheme.bodySmall,
                        ),
                      if (overdue) StatusPill(S.overdue, alert: true),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Щоденні дії — поруч, головна — на всю ширину, про поломку — окремо внизу.
            ActionPair(
              first: OutlinedButton.icon(
                onPressed: enabled ? onFuel : null,
                icon: const Icon(Icons.local_gas_station_outlined),
                label: FieldLabel(S.fuelAdd),
              ),
              second: OutlinedButton.icon(
                onPressed: enabled && canTransfer ? onTransfer : null,
                icon: const Icon(Icons.swap_horiz),
                label: FieldLabel(S.transferTool),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: enabled ? onReturn : null,
              child: Text(S.vehicleReturn),
            ),
            TextButton.icon(
              onPressed: () => openDamageReport(
                context,
                DamageTarget(
                  title: item.title,
                  stage: 'card',
                  vehicleId: item.vehicle.id,
                ),
              ),
              icon: const Icon(Icons.report_problem_outlined),
              label: Text(S.reportDamage),
            ),
          ],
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

  final VehicleTransferItem item;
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.vehicleLabel,
                        style: theme.textTheme.titleSmall,
                      ),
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

class _FuelLogTile extends StatelessWidget {
  const _FuelLogTile({required this.item});

  final FuelLogItem item;

  @override
  Widget build(BuildContext context) {
    final log = item.log;
    final colors = Theme.of(context).colorScheme;
    final status = switch (log.status) {
      FuelLogStatus.pending => StatusChip.waiting(S.fuelPending, colors),
      FuelLogStatus.approved => StatusChip.good(S.fuelApproved, colors),
      FuelLogStatus.rejected => StatusChip.bad(S.fuelRejected, colors),
      FuelLogStatus.unknown => StatusChip.plain(S.statusUnknown, colors),
    };
    return Card(
      child: ListTile(
        title: Text(item.vehicleLabel),
        subtitle: Text(
          '${S.fuelKind(log.kind)} · ${S.litresText(formatNumber(log.liters))} · '
          '${formatPrice(log.amount)}\n${formatDateTime(log.fueledAt)}',
        ),
        isThreeLine: true,
        trailing: status,
      ),
    );
  }
}

/// Діалог вибору одного варіанта зі списку.
class _PickDialog<T> extends StatelessWidget {
  const _PickDialog({
    required this.title,
    required this.options,
    required this.label,
    required this.emptyText,
  });

  final String title;
  final List<T> options;
  final String Function(T) label;
  final String emptyText;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: Text(title),
    children: [
      if (options.isEmpty)
        Padding(padding: const EdgeInsets.all(24), child: Text(emptyText)),
      for (final option in options)
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, option),
          child: Text(label(option)),
        ),
    ],
  );
}
