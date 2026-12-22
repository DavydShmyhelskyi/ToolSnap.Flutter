import 'package:material_ui/material_ui.dart';

import '../../config/strings.dart';
import '../core/widgets.dart';

/// Каркас екранів входу: заголовок, поля по центру, помилка та головна кнопка.
class AuthForm extends StatelessWidget {
  const AuthForm({
    super.key,
    required this.formKey,
    required this.title,
    required this.fields,
    required this.action,
    required this.onSubmit,
    this.busy = false,
    this.error,
    this.footer,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final List<Widget> fields;
  final String action;
  final VoidCallback onSubmit;
  final bool busy;
  final String? error;

  /// Посилання під кнопкою (перехід на інший екран).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: BrandMark(size: 88)),
                    const SizedBox(height: 16),
                    Text(
                      S.appName,
                      style: textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    for (final field in fields) ...[
                      field,
                      const SizedBox(height: 16),
                    ],
                    if (error case final message?) ...[
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: busy ? null : onSubmit,
                      child: busy
                          ? const SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(action),
                    ),
                    ?footer,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
