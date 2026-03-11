import 'package:leemon_mobile/core/models/sale_model.dart';

List<SaleModel> filterSales(List<SaleModel> sales, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return sales;

  return sales.where((sale) {
    final number = sale.number.trim().toLowerCase();
    final id = sale.localId.trim().toLowerCase();
    return number.contains(q) || id.contains(q);
  }).toList();
}
