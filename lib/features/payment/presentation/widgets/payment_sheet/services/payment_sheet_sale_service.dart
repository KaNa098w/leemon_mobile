import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:leemon_mobile/core/models/sale_create_model.dart';
import 'package:leemon_mobile/core/models/sale_create_response.dart';
import 'package:leemon_mobile/core/providers/services/sales_provider.dart';
import 'package:leemon_mobile/core/providers/storage/cashier_provider.dart';
import 'package:leemon_mobile/core/providers/storage/pos_terminal_provider.dart';
import 'package:leemon_mobile/features/payment/domain/payment_kind.dart';

class PaymentSheetSaleService {
  const PaymentSheetSaleService();

  Future<SaleCreateData> createSale({
    required WidgetRef ref,
    required List<dynamic> lines,
    required double total,
    required PaymentKind kind,
  }) async {
    final salesService = ref.read(salesServiceProvider);

    final now = DateTime.now();
    final dateStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final terminal = ref.read(posTerminalProvider);
    final posId = terminal?.id;
    final storeId = terminal?.storeId;
    final userId = ref.read(cashierProvider)?.id;

    if (lines.isEmpty) {
      throw Exception('Пустая корзина');
    }

    final items = lines.map((line) {
      final productId = _getId(line);
      final qty = _getQty(line);
      final lineTotal = _getLineTotal(line);

      if (productId.isEmpty) {
        debugPrint('LINE DEBUG: type=${line.runtimeType} value=$line');
        throw Exception('Не найден product_id у позиции');
      }
      if (qty <= 0) {
        debugPrint('LINE DEBUG: productId=$productId type=${line.runtimeType} value=$line');
        throw Exception('Некорректное quantity у позиции $productId');
      }

      final unitPrice = _getUnitPrice(line, qty, lineTotal);

      return SaleCreateItemRequest(
        productId: productId,
        quantity: qty,
        price: unitPrice,
        totalPrice: lineTotal > 0 ? lineTotal : unitPrice * qty,
      );
    }).toList();

    final req = SaleCreateRequest(
      date: dateStr,
      totalAmount: total,
      paymentMethod: _apiPaymentMethod(kind),
      posId: posId,
      customerId: null,
      userId: userId,
      storeId: storeId,
      items: items,
    );

    final res = await salesService.createSale(body: req);
    return res.data;
  }

  String _apiPaymentMethod(PaymentKind kind) {
    switch (kind) {
      case PaymentKind.cash:
        return 'cash';
      case PaymentKind.card:
        return 'card';
      case PaymentKind.credit:
        return 'credit';
    }
  }

  String _getId(dynamic line) {
    if (line is Map) {
      final v = line['id'] ?? line['product_id'] ?? line['productId'];
      return v?.toString() ?? '';
    }

    try {
      final v = (line as dynamic).id;
      return v?.toString() ?? '';
    } catch (_) {}

    try {
      final v = (line as dynamic).productId;
      return v?.toString() ?? '';
    } catch (_) {}

    try {
      final v = (line as dynamic).product_id;
      return v?.toString() ?? '';
    } catch (_) {}

    return '';
  }

  int _getQty(dynamic line) {
    if (line is Map) {
      final v = line['qty'] ?? line['quantity'];
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    try {
      final v = (line as dynamic).qty;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    } catch (_) {}

    try {
      final v = (line as dynamic).quantity;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    } catch (_) {}

    return 0;
  }

  double _getLineTotal(dynamic line) {
    if (line is Map) {
      final v = line['lineTotal'] ?? line['total_price'] ?? line['totalPrice'];
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '') ?? 0;
    }

    try {
      final v = (line as dynamic).lineTotal;
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '') ?? 0;
    } catch (_) {}

    try {
      final v = (line as dynamic).totalPrice;
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '') ?? 0;
    } catch (_) {}

    return 0;
  }

  double _getUnitPrice(dynamic line, int qty, double lineTotal) {
    if (line is Map) {
      final v = line['price'];
      if (v is num) return v.toDouble();
      final parsed = double.tryParse(v?.toString() ?? '');
      if (parsed != null && parsed > 0) return parsed;
      return qty > 0 ? (lineTotal / qty) : 0;
    }

    try {
      final v = (line as dynamic).price;
      if (v is num) return v.toDouble();
      final parsed = double.tryParse(v?.toString() ?? '');
      if (parsed != null && parsed > 0) return parsed;
    } catch (_) {}

    return qty > 0 ? (lineTotal / qty) : 0;
  }
}
