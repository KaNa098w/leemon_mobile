String fmtEditableAmount(double v) {
  final s = v.toStringAsFixed(2);
  if (s.endsWith('.00')) return s.substring(0, s.length - 3);
  if (s.endsWith('0')) return s.substring(0, s.length - 1);
  return s;
}

double parseAmount(String text) {
  final normalized = text.replaceAll(',', '.').trim();
  return double.tryParse(normalized) ?? 0;
}
