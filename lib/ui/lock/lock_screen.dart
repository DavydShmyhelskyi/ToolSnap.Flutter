import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../core/pin_pad.dart';
import '../core/widgets.dart';
import 'lock_view_model.dart';

/// Екран розблокування при відкритті застосунку. Пошта й пароль тут
/// не питаються: сесія вже є, її відкриває біометрія або PIN-код.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  late final LockViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LockViewModel(auth: context.read())..init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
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
                final side = PinPad.sideBySide(context);
                final compact = PinPad.compact(context);
                return PinPad(
                  onCompleted: vm.submit,
                  errorCount: vm.errorCount,
                  enabled: !vm.checking,
                  extraAction: vm.biometricAvailable
                      ? IconButton(
                          tooltip: S.signInWithBiometrics,
                          onPressed: vm.retryBiometrics,
                          icon: const Icon(Icons.fingerprint, size: 32),
                        )
                      : null,
                  header: [
                    if (!compact) ...[
                      BrandMark(size: side ? 48 : 64),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      S.appName,
                      style: compact
                          ? theme.textTheme.headlineSmall
                          : theme.textTheme.displaySmall,
                    ),
                    const SizedBox(height: 8),
                    if (vm.userName case final name?)
                      Text(name, style: theme.textTheme.titleMedium),
                    SizedBox(height: side || compact ? 8 : 24),
                    Text(S.pinEnter),
                    const SizedBox(height: 16),
                  ],
                  footer: [
                    SizedBox(height: side || compact ? 8 : 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 24),
                      child: Text(
                        vm.error ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                    TextButton(
                      onPressed: vm.forgotPin,
                      child: Text(S.forgotPin, textAlign: TextAlign.center),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
