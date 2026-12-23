import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import 'theme.dart';
import 'widgets.dart';

/// Замість застосунку, коли на старті не відкрилося захищене сховище чи локальна база.
/// Черга невідправлених дій при цьому ціла, тож стирати щось можна лише з дозволу людини.
class StartupFailure extends StatelessWidget {
  const StartupFailure({
    super.key,
    required this.onRetry,
    required this.onStartOver,
  });

  final VoidCallback onRetry;
  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: S.appName,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    locale: Locale(S.language),
    supportedLocales: const [Locale('uk'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Builder(builder: _body),
  );

  Widget _body(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BrandMark(size: 64)),
                  const SizedBox(height: 24),
                  Text(
                    S.startupFailed,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(S.startupFailedHint, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: onRetry, child: Text(S.retry)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _confirm(context),
                    child: Text(S.startOver),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.startOver),
        content: Text(S.startOverText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.startOver),
          ),
        ],
      ),
    );
    if (sure ?? false) onStartOver();
  }
}
