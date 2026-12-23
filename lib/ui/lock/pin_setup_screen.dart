import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../../routing/routes.dart';
import '../core/pin_pad.dart';
import 'lock_view_model.dart';
import '../core/widgets.dart';

/// Створення або зміна PIN-коду.
///
/// Після першого входу створення обов'язкове: екран не можна закрити
/// чи пропустити. Далі пропонуємо біометрію, якщо вона є на пристрої.
class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  late final PinSetupViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PinSetupViewModel(auth: context.read());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _onCompleted(String pin) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await _viewModel.onCompleted(pin)) return;

    if (await _viewModel.shouldOfferBiometrics() && mounted) {
      final enable = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(S.biometricOfferTitle),
          content: Text(S.biometricOfferText),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(S.no),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.pop(context, true),
              child: Text(S.yes),
            ),
          ],
        ),
      );
      if (enable ?? false) await _viewModel.enableBiometrics();
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(_viewModel.changing ? S.pinChanged : S.pinCreated),
      ),
    );
    // Зміна з профілю повертає назад; після входу — на головну.
    if (_viewModel.changing && router.canPop()) {
      router.pop();
    } else {
      router.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      // Обов'язкове створення PIN кнопкою «назад» не обійти.
      canPop: _viewModel.changing,
      child: Scaffold(
        appBar: AppBar(
          title: ScreenTitle(S.quickLogin),
          automaticallyImplyLeading: _viewModel.changing,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: PinPad.sideBySide(context)
                    ? 4
                    : PinPad.compact(context)
                    ? 8
                    : 24,
              ),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  final vm = _viewModel;
                  return PinPad(
                    onCompleted: _onCompleted,
                    resetToken: vm.resetToken,
                    errorCount: vm.errorCount,
                    enabled: !vm.busy,
                    header: [
                      Text(
                        switch (vm.step) {
                          PinSetupStep.current => S.pinCurrent,
                          PinSetupStep.create => S.pinCreate,
                          PinSetupStep.repeat => S.pinRepeat,
                        },
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(S.pinHint, textAlign: TextAlign.center),
                      SizedBox(height: PinPad.compact(context) ? 12 : 24),
                    ],
                    footer: [
                      SizedBox(height: PinPad.compact(context) ? 4 : 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 24),
                        child: Text(
                          vm.error ?? '',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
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
