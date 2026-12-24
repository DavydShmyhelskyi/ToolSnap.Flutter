import 'package:material_ui/material_ui.dart';

/// Число понад 99 розсунуло б кружечок за край екрана.
String countLabel(int count) => count > 99 ? '99+' : '$count';

/// Кружечок із кількістю на куті значка в шапці. Лежить у межах кнопки, тож край екрана чи
/// сусідня кнопка його не обрізають.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => count == 0
      ? child
      : Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            // Прив'язано до правого краю: довше число росте над значком, а не за край кнопки.
            PositionedDirectional(
              top: -6,
              end: -10,
              // Число є ще й у підказці кнопки, а більший шрифт накрив би ним увесь значок.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.1,
                child: Badge(label: Text(countLabel(count), softWrap: false)),
              ),
            ),
          ],
        );
}
