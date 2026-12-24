import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../config/strings.dart';
import '../core/widgets.dart';

/// Камера, що чекає на QR-код, і повертає його текст. Працює без мережі.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _done = false;

  Future<void> _found(BarcodeCapture capture) async {
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null || _done) return;
    _done = true;
    // Камеру звільняємо до закриття: далі її відкриє зйомка інструмента.
    await _controller.stop();
    if (mounted) Navigator.pop(context, raw);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      title: ScreenTitle(S.qrScan),
      actions: [
        IconButton(
          tooltip: S.qrTorch,
          onPressed: _controller.toggleTorch,
          icon: const Icon(Icons.flashlight_on_outlined),
        ),
      ],
    ),
    body: Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _found,
          errorBuilder: (context, error) => ColoredBox(
            color: Colors.black,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error.errorCode == MobileScannerErrorCode.permissionDenied
                          ? S.qrDenied
                          : S.cameraFailed,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                    if (error.errorCode ==
                        MobileScannerErrorCode.permissionDenied) ...[
                      const SizedBox(height: 16),
                      const OpenSettingsButton(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        // Без камери рамка й підказка лише закривали б пояснення.
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, state, child) =>
              state.error == null ? child! : const SizedBox.shrink(),
          child: const _Aim(),
        ),
      ],
    ),
  );
}

/// Рамка й підказка поверх кадру.
class _Aim extends StatelessWidget {
  const _Aim();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const IgnorePointer(
        child: Center(
          child: SizedBox.square(
            dimension: 240,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.fromBorderSide(
                  BorderSide(color: Colors.white, width: 3),
                ),
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ),
          ),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              S.qrHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    ],
  );
}
