import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../core/app_drawer.dart';
import '../core/widgets.dart';
import 'my_tools_view_model.dart';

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
      appBar: AppBar(title: const Text(S.menuMyTools)),
      drawer: const AppDrawer(),
      body: ListenableBuilder(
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
                debt: _viewModel.debt,
              ),
              const SizedBox(height: 8),
              if (_viewModel.items.isEmpty) const EmptyListMessage(S.noTools),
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
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.count, required this.total, this.debt});

  final int count;
  final num total;
  final ({num total, int count})? debt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.totalLiability, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              total > 0 ? formatPrice(total) : '0.00 грн',
              style: theme.textTheme.headlineSmall,
            ),
            Text(S.toolCount(count)),
            if (debt case final debt?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  S.debtLine(formatPrice(debt.total), debt.count),
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final assignment = item.assignment;
    final overdue = assignment?.isOverdue ?? false;
    final dueSoon = assignment?.isDueSoon ?? false;
    final due = assignment?.dueAt;

    return Card(
      // Прострочені та «гарячі» картки виділяємо, як у MAUI-версії.
      color: overdue
          ? colors.errorContainer
          : dueSoon
          ? colors.tertiaryContainer
          : null,
      clipBehavior: Clip.antiAlias,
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
                          color: overdue ? colors.error : colors.tertiary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              Text(formatPrice(item.tool.price)),
            ],
          ),
        ),
      ),
    );
  }
}
