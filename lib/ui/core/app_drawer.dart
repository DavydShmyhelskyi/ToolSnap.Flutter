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
import 'count_badge.dart';
import 'section_tabs.dart';

/// Бічне меню — відповідник flyout-меню MAUI Shell.
/// Біля «Моїх інструментів» — кількість вхідних запитів на передачу.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  /// Другий маршрут того самого пункту (вкладка).
  static const _paired = {
    Routes.myTools: Routes.transfers,
    Routes.history: Routes.liability,
    Routes.workTime: Routes.workReports,
  };

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().user;
    final pending = context.watch<TransferRepository>().pendingCount;
    final store = context.watch<LocalStore>();
    final modules = context.watch<SubscriptionRepository>().modules;
    final current = GoRouterState.of(context).matchedLocation;
    final colors = Theme.of(context).colorScheme;

    Widget item(IconData icon, String title, String route, {int badge = 0}) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          trailing: badge > 0 ? Badge(label: Text(countLabel(badge))) : null,
          selected: current == route || _paired[route] == current,
          onTap: () {
            Navigator.pop(context);
            context.go(route);
          },
        );

    final work = SectionTabs.workSections(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Уся верхня область — картка, що відкриває профіль.
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Card(
                color: colors.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: const ValueKey('profile-card'),
                  contentPadding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                  textColor: colors.onPrimaryContainer,
                  iconColor: colors.onPrimaryContainer,
                  title: Text(user?.fullName ?? S.appName),
                  subtitle: user == null ? null : Text(S.roleTitle(user.role)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(Routes.profile);
                  },
                ),
              ),
            ),
          ),
          item(Icons.home_outlined, S.menuHome, Routes.home),
          item(
            Icons.handyman_outlined,
            S.menuMyTools,
            Routes.myTools,
            badge: pending,
          ),
          item(Icons.travel_explore, S.whereTitle, Routes.where),
          item(Icons.local_shipping_outlined, S.menuVehicles, Routes.vehicles),
          if (work.isNotEmpty)
            item(Icons.schedule_outlined, S.menuWork, work.first.route),
          // Оренда — розрахунки компанії з клієнтом, тому лише для адміністрації.
          if (modules.contains(Modules.toolRental) &&
              !store.demo &&
              (user?.isManager ?? false))
            item(Icons.handshake_outlined, S.menuRentals, Routes.rentals),
          if (!store.demo && (user?.isManager ?? false))
            item(
              Icons.fact_check_outlined,
              S.menuPhotoChecks,
              Routes.photoChecks,
            ),
          item(Icons.map_outlined, S.menuMap, Routes.map),
          item(Icons.history, S.menuHistoryDebts, Routes.history),
          if (store.demo)
            item(Icons.lightbulb_outline, S.menuTour, Routes.tour),
        ],
      ),
    );
  }
}
