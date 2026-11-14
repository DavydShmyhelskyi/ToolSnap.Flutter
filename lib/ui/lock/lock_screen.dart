import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../core/pin_pad.dart';

/// Екран швидкого входу: збережена сесія відкривається PIN-кодом
/// або біометрією. Пароль потрібен лише після виходу чи перебору PIN.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  late final AuthRepository _auth = context.read();

  String? _error;
  int _resetToken = 0;
  bool _checking = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _initBiometrics();
  }

  /// Якщо біометрію ввімкнено — одразу показуємо системний запит.
  Future<void> _initBiometrics() async {
    if (!_auth.biometricEnabled) return;
    final available = await _auth.isBiometricAvailable();
    if (!mounted) return;
    setState(() => _biometricAvailable = available);
    if (available) await _auth.unlockWithBiometrics();
  }

  Future<void> _submit(String pin) async {
    setState(() => _checking = true);
    final result = await _auth.unlockWithPin(pin);
    if (!mounted) return;
    setState(() {
      _checking = false;
      _resetToken++;
      _error = switch (result) {
        PinWrong(:final attemptsLeft) => S.pinWrong(attemptsLeft),
        // Після успіху чи вичерпання спроб маршрутизатор сам змінить екран.
        PinUnlocked() || PinExhausted() => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthRepository>().user;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(S.appName, style: theme.textTheme.displaySmall),
                const SizedBox(height: 8),
                if (user != null)
                  Text(user.fullName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 24),
                Text(S.pinEnter),
                const SizedBox(height: 16),
                PinPad(
                  onCompleted: _submit,
                  resetToken: _resetToken,
                  enabled: !_checking,
                  extraAction: _biometricAvailable
                      ? IconButton(
                          tooltip: S.signInWithBiometrics,
                          onPressed: _auth.unlockWithBiometrics,
                          icon: const Icon(Icons.fingerprint, size: 32),
                        )
                      : null,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 24,
                  child: Text(
                    _error ?? '',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
                TextButton(
                  onPressed: _auth.logout,
                  child: const Text(S.signInWithPassword),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
