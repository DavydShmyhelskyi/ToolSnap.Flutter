import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import 'login_view_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final LoginViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel(auth: context.read());
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = _viewModel;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    if (!await viewModel.login(_email.text.trim(), _password.text)) return;

    // Привітання показуємо до переходу: messenger спільний для всіх екранів.
    final name = viewModel.userName;
    if (name != null) {
      messenger.showSnackBar(SnackBar(content: Text(S.welcomeBack(name))));
    }

    // Після входу паролем PIN-коду ще немає — пропонуємо створити.
    final setUp = !mounted
        ? false
        : await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text(S.quickLoginOfferTitle),
              content: const Text(S.quickLoginOfferText),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(S.notNow),
                ),
                FilledButton.tonal(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(S.setUp),
                ),
              ],
            ),
          );
    viewModel.enterApp();
    if (setUp ?? false) router.go(Routes.pinSetup);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  final viewModel = _viewModel;
                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          S.appName,
                          style: textTheme.displaySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          S.loginTitle,
                          style: textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        TextFormField(
                          controller: _email,
                          decoration: const InputDecoration(labelText: S.email),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.username],
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? S.emailRequired
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _password,
                          decoration: const InputDecoration(
                            labelText: S.password,
                          ),
                          obscureText: true,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) => _submit(),
                          validator: (value) => (value == null || value.isEmpty)
                              ? S.passwordRequired
                              : null,
                        ),
                        if (viewModel.error case final error?) ...[
                          const SizedBox(height: 16),
                          Text(
                            error,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: viewModel.busy ? null : _submit,
                          child: viewModel.busy
                              ? const SizedBox.square(
                                  dimension: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(S.signIn),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
