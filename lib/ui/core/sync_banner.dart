import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/sync/local_store.dart';
import '../../data/sync/sync_service.dart';
import '../../routing/routes.dart';
import '../../utils/json.dart';

/// Смужка стану: що не відправлено чи не пройшло, чи є зв'язок і чи не час
/// підтвердити вхід. Коли все гаразд, її немає.
class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LocalStore>();
    final sync = context.watch<SyncService>();
    final auth = context.watch<AuthRepository>();
    final colors = Theme.of(context).colorScheme;

    Widget line(IconData icon, String text, Color color, {Widget? action}) =>
        Material(
          color: color,
          child: ListTile(
            dense: true,
            leading: Icon(icon),
            title: Text(text),
            trailing: action ?? const Icon(Icons.chevron_right),
            onTap: action == null ? () => context.push(Routes.queue) : null,
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (auth.sessionExpiringSoon)
          line(
            Icons.lock_clock_outlined,
            S.bannerSession(formatDateTime(auth.sessionEndsAt!)),
            colors.errorContainer,
            action: TextButton(
              onPressed: auth.lock,
              child: const Text(S.bannerConfirmIdentity),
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
        if (sync.offline)
          line(
            Icons.cloud_off_outlined,
            S.bannerOffline,
            colors.surfaceContainerHighest,
          ),
      ],
    );
  }
}
