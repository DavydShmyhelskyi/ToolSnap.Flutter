import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/inbox_repository.dart';
import '../../routing/routes.dart';

/// Дзвіночок у шапці кожного основного екрана.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  @override
  void initState() {
    super.initState();
    // Лише читання локальної бази; далі список оновлює синхронізація.
    final userId = context.read<AuthRepository>().user?.id;
    if (userId != null) {
      unawaited(context.read<InboxRepository>().refresh(userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<InboxRepository>().unreadCount;
    return IconButton(
      tooltip: S.notificationsWithCount(unread),
      onPressed: () => context.push(Routes.notifications),
      // Число на значку не озвучуємо окремо: інакше воно стає назвою кнопки («1»)
      // замість підпису «Сповіщення: 1 нове».
      icon: ExcludeSemantics(
        child: Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: const Icon(Icons.notifications_outlined),
        ),
      ),
    );
  }
}
