import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/work_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/sync/local_store.dart';
import '../../routing/routes.dart';

/// Бічне меню — відповідник flyout-меню MAUI Shell.
/// Біля «Передач» показує кількість вхідних запитів, біля черги — дій.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().user;
    final pending = context.watch<TransferRepository>().pendingCount;
    final store = context.watch<LocalStore>();
    final queued = store.actions.length;
    final modules = context.watch<SubscriptionRepository>().modules;
    final isOwner = user?.role == 'owner';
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
          // Додаткові модулі — лише коли компанія їх увімкнула (у демо їх немає).
          if (modules.contains(Modules.workTime) && !store.demo)
            item(Icons.schedule_outlined, S.menuWorkTime, Routes.workTime),
          if (modules.contains(Modules.workReport) && !store.demo)
            item(
              Icons.photo_library_outlined,
              S.menuWorkReports,
              Routes.workReports,
            ),
          if (modules.contains(Modules.toolRental) && !store.demo)
            item(Icons.handshake_outlined, S.menuRentals, Routes.rentals),
          item(Icons.map_outlined, S.menuMap, Routes.map),
          item(
            Icons.cloud_upload_outlined,
            S.menuQueue,
            Routes.queue,
            badge: queued,
          ),
          item(Icons.person_outline, S.menuProfile, Routes.profile),
          // Розробник застосунку теж входить у панель (лише «Ліміт розпізнавань»), а на
          // хостингу — тільки кодом, підтвердженим тут.
          if ((isOwner || user?.role == 'admin' || user?.role == 'appdeveloper') &&
              !store.demo)
            item(Icons.computer_outlined, S.menuAdminLogin, Routes.adminLogin),
          if (isOwner)
            item(
              Icons.workspace_premium_outlined,
              S.menuSubscription,
              Routes.subscription,
            ),
          if (store.demo)
            item(Icons.lightbulb_outline, S.menuTour, Routes.tour),
        ],
      ),
    );
  }
}
