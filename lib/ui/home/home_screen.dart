import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import '../core/sync_banner.dart';

/// Головний екран-хаб: звідси починаються «взяти» та «повернути».
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(S.appName),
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
                  onPressed: () => context.push(Routes.take),
                  icon: const Icon(Icons.arrow_circle_down),
                  label: const Text(S.takeTool),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => context.push(Routes.returnTool),
                  icon: const Icon(Icons.arrow_circle_up),
                  label: const Text(S.returnTool),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
