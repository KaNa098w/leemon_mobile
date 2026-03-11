import 'package:leemon_mobile/core/models/sale_model.dart';

String saleNumber(SaleModel sale) {
  final n = sale.number.trim();
  if (n.isNotEmpty) return n;

  if (sale.localId.isEmpty) return '—';
  return sale.localId.length > 8
      ? sale.localId.substring(sale.localId.length - 8)
      : sale.localId;
}
