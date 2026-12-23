import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../core/widgets.dart';

/// Інструктаж з основних дій. Його можна пропустити й відкрити знову.
class TourScreen extends StatefulWidget {
  const TourScreen({super.key});

  /// Ключ «інструктаж уже показували» для користувача.
  static String seenKey(String userId) => 'tour_seen_$userId';

  @override
  State<TourScreen> createState() => _TourScreenState();
}

class _TourScreenState extends State<TourScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    final userId = context.read<AuthRepository>().user?.id;
    if (userId != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(TourScreen.seenKey(userId), true);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _page == S.tourSteps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(S.tourTitle),
        actions: [
          TextButton(
            // На кольоровій шапці — колір її тексту, інакше кнопка зливається з фоном.
            style: TextButton.styleFrom(
              foregroundColor: theme.appBarTheme.foregroundColor,
            ),
            onPressed: _close,
            child: Text(S.tourSkip),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: S.tourSteps.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                final (title, text) = S.tourSteps[index];
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 56,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          title,
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          text,
                          style: theme.textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(
              children: [
                Text('${_page + 1} / ${S.tourSteps.length}'),
                const Spacer(),
                FilledButton(
                  // Тема розтягує кнопки на всю ширину; у рядку так не можна.
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(140, 48),
                  ),
                  onPressed: last
                      ? _close
                      : () => _controller.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                  child: Text(last ? S.tourDone : S.tourNext),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
