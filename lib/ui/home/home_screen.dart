import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../data/models/work_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/sync/local_store.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import '../core/reload_on_sync.dart';
import '../core/sync_banner.dart';
import '../core/theme.dart';
import '../history/history_screen.dart';
import '../history/history_view_model.dart';
import '../qr/open_scanned.dart';
import '../tour/tour_screen.dart';
import '../core/widgets.dart';
import 'home_view_model.dart';

/// Головний екран: що в мене на руках, дві головні дії, стан зміни й останні події.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final LocalStore _store;
  late final HomeViewModel _viewModel;
  bool _drawerOpen = false;

  @override
  void initState() {
    super.initState();
    // Перший вхід у демо: інструктаж, який можна пропустити.
    _store = context.read<LocalStore>()..addListener(_offerTour);
    final subscription = context.read<SubscriptionRepository>();
    _viewModel = HomeViewModel(
      store: _store,
      tools: context.read(),
      workTime: context.read(),
      tracksTime: () =>
          subscription.modules.contains(Modules.workTime) && !_store.demo,
      history: HistoryViewModel(
        auth: context.read(),
        tools: context.read(),
        transfers: context.read(),
        catalog: context.read(),
        vehicles: context.read(),
      ),
    )..load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerTour());
  }

  Future<void> _offerTour() async {
    final userId = context.read<AuthRepository>().user?.id;
    if (!_store.demo || userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || (prefs.getBool(TourScreen.seenKey(userId)) ?? false)) {
      return;
    }
    // Позначаємо одразу: інструктаж показується один раз, далі — з меню.
    await prefs.setBool(TourScreen.seenKey(userId), true);
    if (mounted) unawaited(context.push(Routes.tour));
  }

  @override
  void dispose() {
    _store.removeListener(_offerTour);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subscription = context.watch<SubscriptionRepository>();
    final canTake = subscription.canCreate;
    final workTime =
        subscription.modules.contains(Modules.workTime) &&
        !context.watch<LocalStore>().demo;

    // Про відкрите меню Android сам не знає: без цього «Назад» закривало б застосунок, а не меню.
    return PopScope(
      canPop: !_drawerOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop();
      },
      child: Scaffold(
        onDrawerChanged: (open) => setState(() => _drawerOpen = open),
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 32),
              const SizedBox(width: 10),
              Flexible(child: FieldLabel(S.appName)),
            ],
          ),
          actions: const [NotificationBell()],
        ),
        drawer: const AppDrawer(),
        bottomNavigationBar: const SafeArea(child: SyncBanner()),
        body: ReloadOnSync(
          onChanged: _viewModel.load,
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  children: [
                    _Greeting(
                      name: context.watch<AuthRepository>().user?.fullName,
                    ),
                    const SizedBox(height: 16),
                    _Stats(viewModel: _viewModel),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: _big,
                      onPressed: canTake
                          ? () => context.push(Routes.take)
                          : null,
                      icon: const Icon(Icons.arrow_circle_down, size: 28),
                      label: Text(S.takeTool),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      style: _big,
                      onPressed: () => context.push(Routes.returnTool),
                      icon: const Icon(Icons.arrow_circle_up, size: 28),
                      label: Text(S.returnTool),
                    ),
                    if (!canTake) ...[
                      const SizedBox(height: 12),
                      Text(
                        S.restrictedHint,
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (qrEnabled(context)) ...[
                      Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: Icon(
                            Icons.qr_code_scanner,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(S.qrScan),
                          subtitle: Text(S.qrScanHint),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => scanTool(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: Icon(
                          Icons.travel_explore,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(S.whereTitle),
                        subtitle: Text(S.whereHint),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(Routes.where),
                      ),
                    ),
                    if (workTime) ...[
                      const SizedBox(height: 8),
                      _ShiftCard(since: _viewModel.shiftSince),
                    ],
                    if (_viewModel.recent.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              S.homeRecent,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go(Routes.history),
                            child: Text(S.homeAll),
                          ),
                        ],
                      ),
                      Card(
                        child: Column(
                          children: [
                            for (final item in _viewModel.recent)
                              HistoryTile(item),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static final _big = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(68),
    textStyle: const TextStyle(
      fontFamily: 'Manrope',
      fontSize: 18,
      fontWeight: FontWeight.w800,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.radius),
    ),
  );
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.homeHello,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (name case final name?)
          Text(name, style: theme.textTheme.headlineSmall),
      ],
    );
  }
}

/// Скільки на руках, прострочено й чекає відповіді; дотик веде до списку.
class _Stats extends StatelessWidget {
  const _Stats({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget tile(
      IconData icon,
      int value,
      String label,
      String route, {
      bool alert = false,
    }) => Expanded(
      child: _StatTile(
        icon: icon,
        value: value,
        label: label,
        color: alert ? colors.errorContainer : null,
        on: alert ? colors.onErrorContainer : null,
        onTap: () => context.go(route),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile(
            Icons.handyman_outlined,
            viewModel.held,
            S.homeHeld,
            Routes.myTools,
          ),
          const SizedBox(width: 8),
          tile(
            Icons.alarm,
            viewModel.overdue,
            S.homeOverdue,
            Routes.myTools,
            alert: viewModel.overdue > 0,
          ),
          const SizedBox(width: 8),
          tile(
            Icons.swap_horiz,
            context.watch<TransferRepository>().pendingCount,
            S.homeTransfers,
            Routes.transfers,
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
    this.color,
    this.on,
  });

  final IconData icon;
  final int value;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final Color? on;

  @override
  Widget build(BuildContext context) {
    final theme = tintedTheme(Theme.of(context), on);
    return Card(
      margin: EdgeInsets.zero,
      color: color,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: on ?? theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text('$value', style: theme.textTheme.headlineSmall),
              // Підпис не переноситься посеред слова, а зменшується.
              FieldLabel(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.since});

  /// Початок відкритої зміни; `null` — зміну не розпочато.
  final DateTime? since;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: Icon(
        since == null ? Icons.schedule : Icons.timelapse,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(since == null ? S.homeShiftOff : S.homeShiftOn),
      subtitle: since == null ? null : Text(formatDateTime(since!)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go(Routes.workTime),
    ),
  );
}
