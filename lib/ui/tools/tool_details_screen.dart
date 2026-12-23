import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../damage/report_screen.dart';
import '../../utils/result.dart';
import '../../data/repositories/damage_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../core/widgets.dart';
import 'my_tools_view_model.dart';

/// Деталі інструменту на руках. Усі дані вже є у списку,
/// тому екран нічого не довантажує.
class ToolDetailsScreen extends StatelessWidget {
  const ToolDetailsScreen({super.key, required this.item});

  final MyToolItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final assignment = item.assignment;
    final due = assignment?.dueAt;

    Widget row(String label, String value) => ListTile(
      title: Text(label),
      trailing: Text(value, style: theme.textTheme.bodyLarge),
    );

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(S.toolDetails)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Center(child: ToolThumbnail(photo: item.photo, size: 200)),
          const SizedBox(height: 16),
          ListTile(
            title: Text(item.title, style: theme.textTheme.headlineSmall),
            subtitle: item.subtitle.isEmpty ? null : Text(item.subtitle),
          ),
          row(S.serialNumber, item.tool.serialNumber ?? '—'),
          row(S.price, formatPrice(item.tool.price)),
          if (assignment != null)
            row(S.takenAt, formatDateTime(assignment.takenAt)),
          row(S.deadline, due == null ? S.noDeadline : formatDateTime(due)),
          if (assignment?.isOverdue ?? false)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                S.overdue,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          LastHolders(toolId: item.tool.id),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => openDamageReport(
                context,
                DamageTarget(
                  title: '${item.title} · ${S.serial(item.tool.serialNumber)}',
                  stage: 'card',
                  toolId: item.tool.id,
                ),
              ),
              icon: const Icon(Icons.report_problem_outlined),
              label: Text(S.reportDamage),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: !context.watch<SubscriptionRepository>().canCreate
                  ? null
                  : () async {
                      final sent = await context.push<bool>(
                        Routes.transferCreate,
                        extra: item,
                      );
                      // Після надсилання запиту повертаємось до списку.
                      if ((sent ?? false) && context.mounted) context.pop();
                    },
              icon: const Icon(Icons.swap_horiz),
              label: Text(S.transferTool),
            ),
          ),
        ],
      ),
    );
  }
}

/// Троє останніх, хто тримав: показується, коли є зв'язок.
class LastHolders extends StatefulWidget {
  const LastHolders({super.key, required this.toolId});

  final String toolId;

  @override
  State<LastHolders> createState() => _LastHoldersState();
}

class _LastHoldersState extends State<LastHolders> {
  late final Future<Result<List<({String name, DateTime takenAt})>>> _holders =
      context.read<DamageRepository>().holders(widget.toolId);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _holders,
    builder: (context, snapshot) => switch (snapshot.data) {
      Ok(:final value) when value.isNotEmpty => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              S.lastHolders,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final holder in value)
            ListTile(
              dense: true,
              title: Text(holder.name),
              subtitle: Text(formatDateTime(holder.takenAt)),
            ),
        ],
      ),
      _ => const SizedBox.shrink(),
    },
  );
}
