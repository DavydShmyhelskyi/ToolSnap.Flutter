import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/inbox_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../routing/routes.dart';

/// Дзвіночок у шапці кожного основного екрана.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  static const _interval = Duration(seconds: 60);

  Timer? _timer;
  late final TransferRepository _transfers;

  @override
  void initState() {
    super.initState();
    // Прийняту чи відхилену передачу прибираємо одразу, не чекаючи таймера.
    _transfers = context.read<TransferRepository>()..addListener(_refresh);
    _refresh();
    _timer = Timer.periodic(_interval, (_) => _refresh());
  }

  void _refresh() {
    final userId = context.read<AuthRepository>().user?.id;
    if (userId != null) {
      unawaited(context.read<InboxRepository>().refresh(userId));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _transfers.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<InboxRepository>().unreadCount;
    return IconButton(
      tooltip: S.notifications,
      onPressed: () => context.push(Routes.notifications),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}
