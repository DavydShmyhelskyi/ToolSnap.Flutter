import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/routes.dart';

/// Стрілка для екрана без бічного меню, який стоїть у стеку сам: інакше піти з нього можна
/// лише системною «Назад». `null` — стрілку поставить сама шапка.
Widget? homeBackButton(BuildContext context) =>
    GoRouter.maybeOf(context) != null &&
        (ModalRoute.of(context)?.isFirst ?? false)
    ? BackButton(onPressed: () => Navigator.maybePop(context))
    : null;

/// Екран, відкритий з push чи відновлений після PIN, стоїть у стеку сам:
/// без цього системна «Назад» закривала б застосунок. Тоді «Назад» веде на головну.
class HomeBackScope extends StatelessWidget {
  const HomeBackScope({super.key, required this.builder, this.onLeave});

  /// Людина йде з екрана сама (а не через блокування, сповіщення чи кінець сесії).
  final VoidCallback? onLeave;

  /// [leading] — кнопка для AppBar; `null`, коли є куди повернутися й без неї.
  final Widget Function(BuildContext context, Widget? leading) builder;

  @override
  Widget build(BuildContext context) {
    final alone =
        GoRouter.maybeOf(context) != null &&
        (ModalRoute.of(context)?.isFirst ?? false);
    void goHome() {
      onLeave?.call();
      context.go(Routes.home);
    }

    return PopScope(
      canPop: !alone,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          onLeave?.call();
          return;
        }
        // Відкрите бічне меню «Назад» спершу закриває.
        if (ModalRoute.of(context)?.willHandlePopInternally ?? false) {
          Navigator.of(context).pop();
        } else {
          goHome();
        }
      },
      child: builder(context, alone ? BackButton(onPressed: goHome) : null),
    );
  }
}
