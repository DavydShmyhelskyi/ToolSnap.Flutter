import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/app_icon_repository.dart';
import '../../data/services/app_icon_service.dart';
import '../core/widgets.dart';

/// Вибір піктограми застосунку з попереднім переглядом.
class AppIconScreen extends StatelessWidget {
  const AppIconScreen({super.key});

  Future<void> _choose(BuildContext context, AppIconVariant variant) async {
    final repository = context.read<AppIconRepository>();
    if (variant == repository.variant) return;

    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.appIconConfirmTitle),
        content: Text(S.appIconWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.appIconApply),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final applied = await repository.select(variant);
    messenger.showSnackBar(
      SnackBar(content: Text(applied ? S.appIconChanged : S.appIconFailed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<AppIconRepository>();

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(S.appIconTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(S.appIconIntro),
          const SizedBox(height: 16),
          if (!repository.isSupported)
            Text(S.appIconUnsupported)
          else
            GridView.extent(
              // На телефоні дві в ряд, у ландшафті — усі поруч.
              maxCrossAxisExtent: 220,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.9,
              children: [
                for (final variant in AppIconVariant.values)
                  _Option(
                    variant: variant,
                    selected: variant == repository.variant,
                    onTap: () => _choose(context, variant),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          Text(S.appIconWarning),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.variant,
    required this.selected,
    required this.onTap,
  });

  final AppIconVariant variant;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = S.appIconName(variant.name);

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: InkWell(
        key: ValueKey('app-icon-${variant.name}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.asset(variant.asset, width: 96, height: 96),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected)
                    Icon(Icons.check_circle, size: 18, color: colors.primary),
                  if (selected) const SizedBox(width: 4),
                  Flexible(child: FieldLabel(title)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
