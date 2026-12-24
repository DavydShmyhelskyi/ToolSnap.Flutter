import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../utils/password.dart';
import '../../utils/result.dart';
import 'auth_form.dart';
import '../core/widgets.dart';

/// Реєстрація власника компанії: створює окрему компанію. Працівники не реєструються
/// самі — їх додає власник компанії у панелі.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthRepository>();
    setState(() {
      _busy = true;
      _error = null;
    });

    final company = _company.text.trim();
    final result = await auth.register(
      RegisterRequest(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        companyName: company.isEmpty ? null : company,
      ),
    );

    if (result is Ok) {
      TextInput.finishAutofillContext();
      // PIN-коду ще немає, тож маршрутизатор одразу відкриє його створення.
      auth.enterApp();
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result case Err(:final message)) _error = message;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: AuthForm(
      formKey: _formKey,
      title: S.registerTitle,
      action: S.registerAction,
      onSubmit: _submit,
      busy: _busy,
      error: _error,
      fields: [
        Text(S.registerHint, style: Theme.of(context).textTheme.bodyMedium),
        TextFormField(
          controller: _name,
          decoration: InputDecoration(label: FieldLabel(S.fullName)),
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          validator: (value) =>
              (value ?? '').trim().length < 2 ? S.fieldRequired : null,
        ),
        TextFormField(
          controller: _company,
          decoration: InputDecoration(label: FieldLabel(S.companyName)),
          textInputAction: TextInputAction.next,
        ),
        TextFormField(
          controller: _email,
          decoration: InputDecoration(label: FieldLabel(S.email)),
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          autocorrect: false,
          textInputAction: TextInputAction.next,
          validator: (value) =>
              (value ?? '').contains('@') ? null : S.emailRequired,
        ),
        TextFormField(
          controller: _password,
          decoration: InputDecoration(label: FieldLabel(S.password)),
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.next,
          validator: (value) =>
              isStrongPassword(value ?? '') ? null : S.passwordTooShort,
        ),
        TextFormField(
          controller: _confirm,
          decoration: InputDecoration(label: FieldLabel(S.repeatPassword)),
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          validator: (value) =>
              value != _password.text ? S.passwordsDiffer : null,
        ),
      ],
    ),
  );
}
