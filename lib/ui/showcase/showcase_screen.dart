import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/showcase_repository.dart';
import '../../routing/routes.dart';
import '../../utils/result.dart';
import '../core/widgets.dart';
import '../core/home_back_scope.dart';

/// Один перемикач режиму презентації, вибір людини й скидання прикладів.
class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<Result<void>> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await action();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = switch (result) {
        Err(:final message) => message,
        Ok() => null,
      };
    });
  }

  Future<void> _toggle(bool on) async {
    final showcase = context.read<ShowcaseRepository>();
    await _run(() async {
      if (on) return showcase.enter();
      await showcase.leave();
      return const Ok(null);
    });
    // Показ починається з головного екрана.
    if (mounted && on && _error == null) context.go(Routes.home);
  }

  Future<void> _reset() async {
    final showcase = context.read<ShowcaseRepository>();
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.showcaseResetTitle),
        content: Text(S.showcaseResetText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.showcaseReset),
          ),
        ],
      ),
    );
    if (sure ?? false) await _run(showcase.reset);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    final theme = Theme.of(context);
    final people = context.read<ShowcaseRepository>().people;
    return Scaffold(
      appBar: AppBar(
        leading: homeBackButton(context),
        title: ScreenTitle(S.showcaseTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: const Icon(Icons.slideshow),
              title: Text(S.showcaseTitle),
              value: auth.inShowcase,
              onChanged: _busy ? null : _toggle,
            ),
          ),
          const SizedBox(height: 16),
          if (_busy) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Semantics(liveRegion: true, child: Text(S.showcasePreparing)),
            const SizedBox(height: 16),
          ],
          if (_error case final error?) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(S.showcaseAbout),
          const SizedBox(height: 8),
          Text(S.showcaseSafe, style: theme.textTheme.bodySmall),
          if (auth.inShowcase && people.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(S.showcaseAs, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final person in people)
                    ListTile(
                      selected: person.id == auth.user?.id,
                      enabled: !_busy,
                      title: Text(person.fullName),
                      subtitle: Text(S.roleTitle(person.role)),
                      trailing: person.id == auth.user?.id
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => _run(
                        () => context.read<ShowcaseRepository>().enter(
                          as: person.id,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _busy ? null : _reset,
              icon: const Icon(Icons.restart_alt),
              label: Text(S.showcaseReset),
            ),
          ],
        ],
      ),
    );
  }
}
