import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/admin_login_repository.dart';
import '../../utils/json.dart';
import '../../utils/result.dart';
import '../core/app_drawer.dart';
import '../core/widgets.dart';

/// Підтвердження входу в панель: власник компанії вводить код з екрана браузера,
/// бачить, звідки його запитано, і підтверджує або відхиляє.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _code = TextEditingController();
  AdminLoginRequest? _request;
  String? _error;
  String? _done;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final code = _code.text.trim();
    if (code.length != 6) {
      setState(() => _error = S.adminLoginCodeHint);
      return;
    }
    final repository = context.read<AdminLoginRepository>();
    setState(() {
      _busy = true;
      _error = null;
      _done = null;
    });
    final result = await repository.find(code);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case Ok(:final value):
          _request = value;
        case Err(:final message):
          _error = message;
      }
    });
  }

  Future<void> _review({required bool approve}) async {
    final request = _request;
    if (request == null) return;
    final repository = context.read<AdminLoginRepository>();
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await repository.review(request.id, approve: approve);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case Ok():
          _request = null;
          _code.clear();
          _done = approve ? S.adminLoginApproved : S.adminLoginDenied;
        case Err(:final message):
          _error = message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final request = _request;

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(S.menuAdminLogin)),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(S.adminLoginIntro),
          const SizedBox(height: 16),
          if (request == null) ...[
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              enabled: !_busy,
              decoration: InputDecoration(label: FieldLabel(S.adminLoginCode)),
              onSubmitted: (_) => _find(),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _busy ? null : _find,
              child: Text(S.adminLoginFind),
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.adminLoginRequest,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(S.adminLoginBrowser(request.browser)),
                    Text(S.adminLoginWhen(formatDateTime(request.requestedAt))),
                    const SizedBox(height: 12),
                    Text(
                      S.adminLoginWarning,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : () => _review(approve: true),
              child: Text(S.adminLoginApprove),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _busy ? null : () => _review(approve: false),
              child: Text(S.adminLoginDeny),
            ),
          ],
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (_done case final done?)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(done, style: theme.textTheme.titleSmall),
            ),
        ],
      ),
    );
  }
}
