import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../routing/routes.dart';

/// Бічне меню — відповідник flyout-меню MAUI Shell.
/// Біля «Передач» показує кількість вхідних запитів.
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  void initState() {
    super.initState();
    // Меню створюється при кожному відкритті — тоді ж оновлюємо бейдж.
    final userId = context.read<AuthRepository>().user?.id;
    if (userId != null) {
      context.read<TransferRepository>().pendingIncoming(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().user;
    final pending = context.watch<TransferRepository>().pendingCount;
    final current = GoRouterState.of(context).matchedLocation;
    final colors = Theme.of(context).colorScheme;

    Widget item(IconData icon, String title, String route, {int badge = 0}) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          trailing: badge > 0 ? Badge(label: Text('$badge')) : null,
          selected: current == route,
          onTap: () {
            Navigator.pop(context);
            context.go(route);
          },
        );

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  S.appName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (user != null)
                  Text(
                    user.fullName,
                    style: TextStyle(color: colors.onPrimary),
                  ),
              ],
            ),
          ),
          item(Icons.home_outlined, S.menuHome, Routes.home),
          item(Icons.handyman_outlined, S.menuMyTools, Routes.myTools),
          item(
            Icons.swap_horiz,
            S.menuTransfers,
            Routes.transfers,
            badge: pending,
          ),
          item(Icons.local_shipping_outlined, S.menuVehicles, Routes.vehicles),
          item(Icons.history, S.menuHistory, Routes.history),
          item(
            Icons.account_balance_wallet_outlined,
            S.menuLiability,
            Routes.liability,
          ),
          item(Icons.map_outlined, S.menuMap, Routes.map),
          item(Icons.person_outline, S.menuProfile, Routes.profile),
        ],
      ),
    );
  }
}
