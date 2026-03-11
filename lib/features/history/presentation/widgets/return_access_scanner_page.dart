import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ReturnAccessScannerPage extends StatefulWidget {
  const ReturnAccessScannerPage({super.key});

  @override
  State<ReturnAccessScannerPage> createState() =>
      _ReturnAccessScannerPageState();
}

class _ReturnAccessScannerPageState extends State<ReturnAccessScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _returnCode(String raw) {
    final code = raw.trim();
    if (code.isEmpty || _handled) return;
    _handled = true;
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              if (capture.barcodes.isEmpty) return;
              final raw = capture.barcodes.first.rawValue;
              if (raw == null) return;
              _returnCode(raw);
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _controller.toggleTorch(),
                    icon: const Icon(
                      Icons.flashlight_on_outlined,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            left: 24,
            right: 24,
            bottom: 120,
            child: Text(
              'Сканируйте штрихкод доступа к возврату.\nРучной ввод отключен.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
