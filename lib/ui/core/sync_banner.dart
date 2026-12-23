import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/sync/local_store.dart';
import '../../data/sync/sync_service.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';

/// Смужка стану: що не відправлено чи не пройшло, чи є зв'язок і чи не час
/// підтвердити вхід. Показується один, найважливіший стан; коли все гаразд, її немає.
class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LocalStore>();
    final sync = context.watch<SyncService>();
    final auth = context.watch<AuthRepository>();
    final subscription = context.watch<SubscriptionRepository>();
    final colors = Theme.of(context).colorScheme;
    final isOwner = auth.user?.role == 'owner';
    final days = subscription.daysLeft;

    Widget line(IconData icon, String text, Color color, {Widget? action}) =>
        Material(
          color: color,
          child: InkWell(
            onTap: action == null ? () => context.push(Routes.queue) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(icon),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text)),
                  action ?? const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        );

    Widget payAction() => TextButton(
      onPressed: () => context.push(Routes.subscription),
      child: Text(S.demoPay),
    );

    // Лише одна смужка — з найважливішим станом (порядок нижче — за важливістю), а не до
    // п'яти одна над одною (docs/ui-ux.md, В9). Решту видно в «Черзі».
    final lines = <Widget>[
        if (auth.inShowcase)
          line(
            Icons.slideshow,
            S.showcaseBanner,
            colors.secondaryContainer,
            action: TextButton(
              onPressed: () => context.push(Routes.showcase),
              child: Text(S.showcaseManage),
            ),
          )
        else if (store.demo)
          line(
            Icons.science_outlined,
            S.demoBanner,
            colors.secondaryContainer,
            action: isOwner ? payAction() : null,
          )
        else if (subscription.isRestricted)
          line(
            Icons.lock_outline,
            isOwner ? S.bannerRestricted : S.bannerRestrictedWorker,
            colors.errorContainer,
            action: isOwner ? payAction() : null,
          )
        else if (subscription.state == SubscriptionState.grace)
          line(
            Icons.hourglass_bottom,
            S.bannerGrace(
              formatDateTime(subscription.restrictedFrom ?? DateTime.now()),
            ),
            colors.tertiaryContainer,
            action: isOwner ? payAction() : null,
          )
        else if (isOwner &&
            subscription.state == SubscriptionState.active &&
            days != null &&
            days <= 7)
          line(
            Icons.event_available_outlined,
            S.bannerSubscriptionEnds(days),
            colors.tertiaryContainer,
            action: payAction(),
          ),
        if (auth.sessionExpiringSoon)
          line(
            Icons.lock_clock_outlined,
            S.bannerSession(formatDateTime(auth.sessionEndsAt!)),
            colors.errorContainer,
            action: TextButton(
              onPressed: auth.lock,
              child: Text(S.bannerConfirmIdentity),
            ),
          ),
        if (store.failedCount > 0)
          line(
            Icons.error_outline,
            S.bannerFailed(store.failedCount),
            colors.errorContainer,
          ),
        if (store.pendingCount > 0)
          line(
            Icons.cloud_upload_outlined,
            S.bannerPending(store.pendingCount),
            colors.tertiaryContainer,
          ),
        if (sync.offline && store.hasData)
          line(
            Icons.cloud_off_outlined,
            S.bannerOffline,
            colors.surfaceContainerHighest,
          ),
    ];
    return lines.isEmpty
        ? const SizedBox.shrink()
        : Semantics(liveRegion: true, child: lines.first);
  }
}
