import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/app_drawer.dart';
import '../core/widgets.dart';

/// Стан підписки й оплата. Оплачує лише замовник; сума й результат — від сервера.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String? _paying;
  String? _error;

  @override
  void initState() {
    super.initState();
    context.read<SubscriptionRepository>().refresh();
  }

  Future<void> _pay(String period) async {
    final subscription = context.read<SubscriptionRepository>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _paying = period;
      _error = null;
    });
    final result = await subscription.pay(period);
    if (!mounted) return;
    setState(() => _paying = null);

    if (result case Err(:final message)) {
      setState(() => _error = message);
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(S.paymentDone)));
    await showDialog<void>(
      context: context,
      builder: (context) => _PaidDialog(url: subscription.adminPanelUrl),
    );
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final subscription = context.watch<SubscriptionRepository>();
    final isOwner = context.watch<AuthRepository>().user?.role == 'owner';
    final theme = Theme.of(context);

    final status = switch (subscription.state) {
      SubscriptionState.demo => S.subscriptionDemo,
      SubscriptionState.active => S.subscriptionActive(
        formatDateTime(subscription.activeUntil ?? DateTime.now()),
      ),
      SubscriptionState.grace => S.subscriptionGrace(
        formatDateTime(subscription.restrictedFrom ?? DateTime.now()),
      ),
      SubscriptionState.restricted => S.subscriptionRestricted,
      SubscriptionState.unknown => S.requestFailed,
    };

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(S.subscriptionTitle)),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(status, style: theme.textTheme.bodyLarge),
            ),
          ),
          if (!isOwner)
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(S.subscriptionWorkerHint),
            )
          else ...[
            const SizedBox(height: 16),
            for (final plan in subscription.plans)
              Card(
                child: ListTile(
                  title: Text(S.planName(plan.period)),
                  subtitle: Text(
                    S.planPrice(plan.price, subscription.currency),
                  ),
                  trailing: SizedBox(
                    width: 132,
                    child: FilledButton(
                      onPressed: _paying == null
                          ? () => _pay(plan.period)
                          : null,
                      child: _paying == plan.period
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(S.pay, softWrap: false),
                            ),
                    ),
                  ),
                ),
              ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  error,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Після оплати: де відкрити панель і як увійти.
class _PaidDialog extends StatelessWidget {
  const _PaidDialog({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(S.paymentDoneTitle),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.adminPanel, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        SelectableText(url ?? S.adminPanelNoUrl),
        const SizedBox(height: 12),
        Text(S.adminPanelHow),
      ],
    ),
    actions: [
      FilledButton(
        onPressed: () => Navigator.pop(context),
        child: Text(S.ok),
      ),
    ],
  );
}
