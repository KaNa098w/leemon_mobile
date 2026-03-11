import 'package:flutter/material.dart';
import 'package:leemon_mobile/features/scanner/presentation/pages/barcode_scanner_screen.dart';

Future<String?> showReturnAccessKeyDialog(BuildContext context) async {
  final value = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const BarcodeScannerPage(),
    ),
  );
  if (value == null) return null;

  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
