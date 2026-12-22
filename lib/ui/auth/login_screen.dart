import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import 'login_view_model.dart';
import '../core/widgets.dart';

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
  bool _showPassword = false;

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

    if (!await viewModel.login(_email.text.trim(), _password.text)) return;
    // Вхід вдався: менеджер паролів пропонує зберегти пару.
    TextInput.finishAutofillContext();

    // Привітання показуємо до переходу: messenger спільний для всіх екранів.
    final name = viewModel.userName;
    if (name != null) {
      messenger.showSnackBar(SnackBar(content: Text(S.welcomeBack(name))));
    }

    // PIN-коду ще немає, тож маршрутизатор одразу відкриє його створення.
    viewModel.enterApp();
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
                  return AutofillGroup(
                    onDisposeAction: AutofillContextAction.cancel,
                    child: Form(
                      key: _formKey,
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
                            S.loginTitle,
                            style: textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          TextFormField(
                            controller: _email,
                            decoration: InputDecoration(
                              label: FieldLabel(S.loginField),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                            ],
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                ? S.loginRequired
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            decoration: InputDecoration(
                              label: FieldLabel(S.password),
                              // Показати пароль, щоб перевірити введене (docs/ui-ux.md, В11).
                              suffixIcon: IconButton(
                                tooltip: _showPassword
                                    ? S.hidePassword
                                    : S.showPassword,
                                icon: Icon(
                                  _showPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _showPassword = !_showPassword,
                                ),
                              ),
                            ),
                            obscureText: !_showPassword,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _submit(),
                            validator: (value) =>
                                (value == null || value.isEmpty)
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
                                : Text(S.signIn),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: viewModel.busy
                                ? null
                                : () => context.push(Routes.register),
                            child: Text(S.registerCompany),
                          ),
                        ],
                      ),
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
