import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/models/work_models.dart';
import '../../data/sync/local_store.dart';
import '../../routing/routes.dart';
import 'count_badge.dart';

/// Системний шрифт збільшено настільки, що рівні вкладки вже не вміщають підписів.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 12;

typedef Section = ({String route, String label, int badge});

/// Вкладки суміжних розділів під шапкою: один «екран» на кілька маршрутів.
class SectionTabs extends StatelessWidget implements PreferredSizeWidget {
  const SectionTabs({super.key, required this.current});

  final String current;

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) {
    final sections = sectionsFor(context, current);
    if (sections.length < 2) return const SizedBox.shrink();
    final index = sections.indexWhere((s) => s.route == current);

    return DefaultTabController(
      key: ValueKey('$current-${sections.length}'),
      length: sections.length,
      initialIndex: index,
      child: TabBar(
        isScrollable: largeText(context),
        tabAlignment: largeText(context) ? TabAlignment.start : null,
        onTap: (i) {
          if (i != index) context.go(sections[i].route);
        },
        tabs: [
          for (final section in sections)
            Tab(
              child: Badge(
                isLabelVisible: section.badge > 0,
                label: Text(countLabel(section.badge)),
                offset: const Offset(16, -6),
                child: Text(section.label),
              ),
            ),
        ],
      ),
    );
  }

  static List<Section> sectionsFor(BuildContext context, String route) {
    if (route == Routes.myTools || route == Routes.transfers) {
      return [
        (route: Routes.myTools, label: S.tabTools, badge: 0),
        (
          route: Routes.transfers,
          label: S.menuTransfers,
          badge: context.watch<TransferRepository>().pendingCount,
        ),
      ];
    }
    if (route == Routes.history || route == Routes.liability) {
      return [
        (route: Routes.history, label: S.tabHistory, badge: 0),
        (route: Routes.liability, label: S.tabDebts, badge: 0),
      ];
    }
    return workSections(context);
  }

  /// Розділи «Роботи» — лише ввімкнені модулі (у демо їх немає).
  static List<Section> workSections(BuildContext context) {
    final modules = context.watch<SubscriptionRepository>().modules;
    final demo = context.watch<LocalStore>().demo;
    return [
      if (modules.contains(Modules.workTime) && !demo)
        (route: Routes.workTime, label: S.menuWorkTime, badge: 0),
      if (modules.contains(Modules.workReport) && !demo)
        (route: Routes.workReports, label: S.menuWorkReports, badge: 0),
    ];
  }
}
