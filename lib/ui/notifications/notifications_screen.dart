import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/inbox_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../utils/json.dart';
import '../core/widgets.dart';
import '../core/home_back_scope.dart';

/// Список сповіщень. Відкриття екрана позначає їх прочитаними,
/// але нові лишаються виділеними, доки екран відкритий.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Set<String> _fresh = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final inbox = context.read<InboxRepository>();
    final userId = context.read<AuthRepository>().user?.id;
    if (userId == null) return;
    await inbox.refresh(userId);
    if (!mounted) return;
    setState(() {
      _fresh.addAll(inbox.items.where(inbox.isUnread).map((n) => n.key));
    });
    await inbox.markAllRead();
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<InboxRepository>().items;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: ScreenTitle(S.notifications),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<SyncService>().sync();
          await _load();
        },
        child: ListView(
          children: [
            if (items.isEmpty) EmptyListMessage(S.noNotifications),
            for (final notice in items)
              ListTile(
                // Нове видно з легкого тла, крапки й жирнішого заголовка.
                tileColor: _fresh.contains(notice.key)
                    ? colors.primary.withValues(alpha: 0.06)
                    : null,
                trailing: _fresh.contains(notice.key)
                    ? Icon(
                        Icons.circle,
                        size: 10,
                        color: colors.primary,
                        semanticLabel: S.notificationNew,
                      )
                    : null,
                leading: switch (notice.kind) {
                  NoticeKind.accident => Icon(
                    Icons.car_crash_outlined,
                    color: colors.error,
                  ),
                  NoticeKind.debt => Icon(
                    Icons.account_balance_wallet_outlined,
                    color: colors.error,
                  ),
                  NoticeKind.receiptRejected => Icon(
                    Icons.cancel_outlined,
                    color: colors.error,
                  ),
                  NoticeKind.receiptAccepted => Icon(
                    Icons.check_circle_outline,
                    color: colors.primary,
                  ),
                  NoticeKind.transfer => Icon(
                    Icons.swap_horiz,
                    color: colors.tertiary,
                  ),
                },
                title: Text(
                  notice.title,
                  style: _fresh.contains(notice.key)
                      ? const TextStyle(fontWeight: FontWeight.w800)
                      : null,
                ),
                subtitle: Text('${notice.text}\n${formatDateTime(notice.at)}'),
                isThreeLine: true,
                onTap: () => context.go(notice.route),
              ),
          ],
        ),
      ),
    );
  }
}
