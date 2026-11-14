import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/routes.dart';
import '../core/pin_pad.dart';

enum _Step { current, create, repeat }

/// Створення або зміна PIN-коду: (поточний PIN) → новий → повтор.
/// Після створення пропонує ввімкнути біометрію, якщо вона є на пристрої.
class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  late final AuthRepository _auth = context.read();

  // Запам'ятовуємо на старті: після збереження PIN уже буде в обох випадках.
  // Зміна PIN починається з перевірки поточного.
  late final bool _changing;
  late _Step _step;

  @override
  void initState() {
    super.initState();
    _changing = _auth.hasPin;
    _step = _changing ? _Step.current : _Step.create;
  }

  String? _first;
  String? _error;
  int _resetToken = 0;
  bool _busy = false;

  Future<void> _onCompleted(String pin) async {
    switch (_step) {
      case _Step.current:
        setState(() => _busy = true);
        final result = await _auth.checkPin(pin);
        if (!mounted) return;
        setState(() {
          _busy = false;
          _resetToken++;
          switch (result) {
            case PinUnlocked():
              _step = _Step.create;
              _error = null;
            case PinWrong(:final attemptsLeft):
              _error = S.pinWrong(attemptsLeft);
            case PinExhausted():
              // Сесію завершено; маршрутизатор відкриє екран входу.
              _error = null;
          }
        });
      case _Step.create:
        setState(() {
          _first = pin;
          _step = _Step.repeat;
          _error = null;
          _resetToken++;
        });
      case _Step.repeat:
        if (pin != _first) {
          setState(() {
            _first = null;
            _step = _Step.create;
            _error = S.pinMismatch;
            _resetToken++;
          });
          return;
        }
        await _save(pin);
    }
  }

  Future<void> _save(String pin) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    await _auth.setPin(pin);

    // Біометрію пропонуємо лише при першому створенні PIN.
    if (!_changing &&
        !_auth.biometricEnabled &&
        await _auth.isBiometricAvailable() &&
        mounted) {
      final enable = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(S.biometricOfferTitle),
          content: const Text(S.biometricOfferText),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(S.notNow),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(S.enable),
            ),
          ],
        ),
      );
      if (enable ?? false) await _auth.setBiometricEnabled(true);
    }

    messenger.showSnackBar(
      SnackBar(content: Text(_changing ? S.pinChanged : S.pinCreated)),
    );
    // З профілю повертаємось назад; після входу — на головну.
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(S.quickLogin)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  switch (_step) {
                    _Step.current => S.pinCurrent,
                    _Step.create => S.pinCreate,
                    _Step.repeat => S.pinRepeat,
                  },
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(S.pinHint, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                PinPad(
                  onCompleted: _onCompleted,
                  resetToken: _resetToken,
                  enabled: !_busy,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 24,
                  child: Text(
                    _error ?? '',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
