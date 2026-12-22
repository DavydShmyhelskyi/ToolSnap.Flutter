import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/reload_on_sync.dart';
import '../core/sync_banner.dart';
import '../core/notification_bell.dart';
import '../core/widgets.dart';
import 'my_tools_view_model.dart';
import '../core/section_tabs.dart';

/// Інструменти, які користувач узяв і ще не повернув.
class MyToolsScreen extends StatefulWidget {
  const MyToolsScreen({super.key});

  @override
  State<MyToolsScreen> createState() => _MyToolsScreenState();
}

class _MyToolsScreenState extends State<MyToolsScreen> {
  late final MyToolsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MyToolsViewModel(
      auth: context.read(),
      tools: context.read(),
      catalog: context.read(),
      notifications: context.read(),
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FieldLabel(S.menuMyTools),
        actions: const [NotificationBell()],
        bottom: const SectionTabs(current: Routes.myTools),
      ),
      drawer: const AppDrawer(),
      bottomNavigationBar: const SafeArea(child: SyncBanner()),
      body: ReloadOnSync(
        onChanged: _viewModel.load,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => AsyncBody(
            loading: _viewModel.loading,
            error: _viewModel.error,
            onRefresh: _viewModel.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Summary(
                  count: _viewModel.items.length,
                  total: _viewModel.totalValue,
                ),
                const SizedBox(height: 8),
                if (_viewModel.items.isEmpty)
                  // Порожньо — одразу пропонуємо наступну дію (docs/ui-ux.md, U5).
                  EmptyListMessage(
                    S.noTools,
                    icon: Icons.handyman_outlined,
                    actionLabel: S.takeTool,
                    onAction: () => context.push(Routes.take),
                  ),
                for (final item in _viewModel.items)
                  _ToolCard(
                    item: item,
                    // Після повернення з деталей список міг змінитися
                    // (наприклад, створено передачу) — оновлюємо.
                    onTap: () async {
                      await context.push(Routes.toolDetails, extra: item);
                      await _viewModel.load();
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

class _Summary extends StatelessWidget {
  const _Summary({required this.count, required this.total});

  final int count;
  final num total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = tintedTheme(Theme.of(context), colors.onPrimaryContainer);
    return Card(
      color: colors.primaryContainer,
      child: OnTint(
        color: colors.onPrimaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.totalLiability, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                total > 0 ? formatPrice(total) : S.priceText('0.00'),
                style: theme.textTheme.headlineSmall,
              ),
              Text(S.toolCount(count)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.item, required this.onTap});

  final MyToolItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final assignment = item.assignment;
    final overdue = assignment?.isOverdue ?? false;
    final dueSoon = assignment?.isDueSoon ?? false;
    final on = overdue
        ? colors.onErrorContainer
        : dueSoon
        ? colors.onTertiaryContainer
        : null;
    final theme = tintedTheme(Theme.of(context), on);
    final due = assignment?.dueAt;

    return Card(
      // Прострочені та «гарячі» картки виділяємо, як у MAUI-версії.
      color: overdue
          ? colors.errorContainer
          : dueSoon
          ? colors.tertiaryContainer
          : null,
      clipBehavior: Clip.antiAlias,
      child: OnTint(
        color: on,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ToolThumbnail(photo: item.photo),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: theme.textTheme.titleMedium),
                      if (item.subtitle.isNotEmpty) Text(item.subtitle),
                      Text(
                        S.serial(item.tool.serialNumber),
                        style: theme.textTheme.bodySmall,
                      ),
                      if (due != null)
                        Text(
                          S.dueAt(formatDateTime(due)),
                          style: theme.textTheme.bodySmall,
                        ),
                      if (overdue || dueSoon)
                        Text(
                          overdue ? S.overdue : S.dueSoon,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
                // З великим шрифтом ціна зменшується, а не виходить за картку.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.3,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(formatPrice(item.tool.price)),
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
