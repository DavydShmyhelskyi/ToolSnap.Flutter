import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/sync/local_store.dart';
import '../../routing/routes.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import '../core/sync_banner.dart';
import '../tour/tour_screen.dart';
import '../core/widgets.dart';

/// Головний екран-хаб: звідси починаються «взяти» та «повернути».
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final LocalStore _store;

  @override
  void initState() {
    super.initState();
    // Перший вхід у демо: інструктаж, який можна пропустити.
    _store = context.read<LocalStore>()..addListener(_offerTour);
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerTour());
  }

  Future<void> _offerTour() async {
    final userId = context.read<AuthRepository>().user?.id;
    if (!_store.demo || userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || (prefs.getBool(TourScreen.seenKey(userId)) ?? false)) {
      return;
    }
    // Позначаємо одразу: інструктаж показується один раз, далі — з меню.
    await prefs.setBool(TourScreen.seenKey(userId), true);
    if (mounted) unawaited(context.push(Routes.tour));
  }

  @override
  void dispose() {
    _store.removeListener(_offerTour);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: FieldLabel(S.appName),
        actions: const [NotificationBell()],
      ),
      drawer: const AppDrawer(),
      bottomNavigationBar: const SafeArea(child: SyncBanner()),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  S.homeSubtitle,
                  style: textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: context.watch<SubscriptionRepository>().canCreate
                      ? () => context.push(Routes.take)
                      : null,
                  icon: const Icon(Icons.arrow_circle_down),
                  label: Text(S.takeTool),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => context.push(Routes.returnTool),
                  icon: const Icon(Icons.arrow_circle_up),
                  label: Text(S.returnTool),
                ),
                if (!context.watch<SubscriptionRepository>().canCreate) ...[
                  const SizedBox(height: 16),
                  Text(
                    S.restrictedHint,
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
