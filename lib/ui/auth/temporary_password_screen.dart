import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../utils/password.dart';
import '../../utils/result.dart';
import 'auth_form.dart';
import '../core/widgets.dart';

/// Перший вхід працівника: замість тимчасового пароля задається власний.
class TemporaryPasswordScreen extends StatefulWidget {
  const TemporaryPasswordScreen({super.key});

  @override
  State<TemporaryPasswordScreen> createState() =>
      _TemporaryPasswordScreenState();
}

class _TemporaryPasswordScreenState extends State<TemporaryPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthRepository>();
    final userId = auth.user?.id;
    if (userId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await context.read<UserRepository>().changePassword(
      userId: userId,
      currentPassword: _current.text,
      newPassword: _next.text,
    );

    // Маршрутизатор сам поведе далі, щойно позначку знято.
    if (result is Ok) {
      TextInput.finishAutofillContext();
      return auth.markPasswordChanged();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result case Err(:final message)) _error = message;
    });
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String value) validate, [
    String hint = AutofillHints.newPassword,
  ]) => TextFormField(
    controller: controller,
    obscureText: true,
    autofillHints: [hint],
    decoration: InputDecoration(label: FieldLabel(label)),
    validator: (value) =>
        (value == null || value.isEmpty) ? S.fieldRequired : validate(value),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuthForm(
      formKey: _formKey,
      title: S.temporaryPasswordTitle,
      action: S.savePassword,
      onSubmit: _submit,
      busy: _busy,
      error: _error,
      footer: TextButton(
        onPressed: context.read<AuthRepository>().logout,
        child: Text(S.signOut),
      ),
      fields: [
        Text(
          S.temporaryPasswordHint,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        _field(
          _current,
          S.temporaryPassword,
          (_) => null,
          AutofillHints.password,
        ),
        _field(_next, S.newPassword, (value) {
          if (!isStrongPassword(value)) return S.passwordTooShort;
          return value == _current.text ? S.passwordSameAsTemporary : null;
        }),
        _field(
          _confirm,
          S.confirmPassword,
          (value) => value != _next.text ? S.passwordsDiffer : null,
        ),
      ],
    ),
  );
}
