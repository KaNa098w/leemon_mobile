import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:leemon_mobile/core/app_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  final TextEditingController _manualCtrl = TextEditingController();

  bool _popped = false;

  @override
  void dispose() {
    _manualCtrl.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _returnResult(String code) {
    final value = code.trim();
    if (value.isEmpty) return;
    if (_popped) return;
    _popped = true;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1) CAMERA
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              final barcodes = capture.barcodes;
              if (barcodes.isEmpty) return;

              final raw = barcodes.first.rawValue;
              if (raw == null) return;

              _returnResult(raw);
            },
          ),

          IgnorePointer(
            child: Center(
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = (c.maxWidth * 0.86).clamp(260.0, 520.0);
                  final h = (w * 0.40).clamp(140.0, 220.0);

                  return CustomPaint(
                    size: Size(c.maxWidth, c.maxHeight),
                    painter: _ScannerOverlayPainter(
                      holeSize: Size(w, h),
                      radius: 18,
                      dimColor: Colors.black.withOpacity(0.35),
                      holeFill: Colors.white.withOpacity(0.10),
                      redLineColor: const Color(0xFFE53935),
                    ),
                  );
                },
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  _TopIconButton(
                    icon: Icons.close,
                    onTap: () => context.goNamed(AppRouter.mainName),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SearchField(
                      controller: _manualCtrl,
                      onSubmitted: _returnResult,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _TopIconButton(
                    icon: Icons.flashlight_on_outlined,
                    onTap: () => _controller.toggleTorch(),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            left: 20,
            right: 20,
            bottom: 300,
            child: Text(
              'Поместите штрихкод в рамку, чтобы\nнайти его в каталоге',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassBox extends StatelessWidget {
  const _GlassBox({
    required this.child,
    this.height = 44,
    this.radius = 18,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double height;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            // чуть ярче, чтобы не выглядело темно на фоне камеры
            color: const Color(0x33FFFFFF), // ~20% белого
            border: Border.all(color: Colors.white.withOpacity(0.10)),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  const _TopIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _GlassBox(
      radius: 14,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(child: Icon(icon, color: Colors.white, size: 22)),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return _GlassBox(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: onSubmitted,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        cursorColor: Colors.white,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Код товара',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.70)),
          prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.70)),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  _ScannerOverlayPainter({
    required this.holeSize,
    required this.radius,
    required this.dimColor,
    required this.holeFill,
    required this.redLineColor,
  });

  final Size holeSize;
  final double radius;
  final Color dimColor;
  final Color holeFill;
  final Color redLineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final rect = Rect.fromCenter(
      center: center,
      width: holeSize.width,
      height: holeSize.height,
    );

    final holeRRect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    // 1) затемняем ВСЁ, но делаем "дырку" под рамку
    final overlayPath = Path()..addRect(Offset.zero & size);
    final holePath = Path()..addRRect(holeRRect);

    final dimPaint =
        Paint()
          ..color = dimColor
          ..style = PaintingStyle.fill;

    canvas.drawPath(
      Path.combine(PathOperation.difference, overlayPath, holePath),
      dimPaint,
    );

    // 2) "стекло" внутри рамки (чуть подсветить окно)
    final holePaint = Paint()..color = holeFill;
    canvas.drawRRect(holeRRect, holePaint);

    // 3) красная линия
    final y = rect.center.dy;
    final linePaint =
        Paint()
          ..color = redLineColor
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(rect.left + 14, y),
      Offset(rect.right - 14, y),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) {
    return oldDelegate.holeSize != holeSize ||
        oldDelegate.radius != radius ||
        oldDelegate.dimColor != dimColor ||
        oldDelegate.holeFill != holeFill ||
        oldDelegate.redLineColor != redLineColor;
  }
}
