class SaleCreateItemRequest {
  final String productId;
  final num quantity;
  final num price;
  final num totalPrice;

  const SaleCreateItemRequest({
    required this.productId,
    required this.quantity,
    required this.price,
    required this.totalPrice,
  });

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'quantity': quantity,
        'price': price,
        'total_price': totalPrice,
      };
}

class SaleCreateRequest {
  /// Формат как в Swagger: "2023-10-25 14:30:00"
  final String date;
  final num totalAmount;
  final String paymentMethod; // "cash" | "card" ... (как на бэке)
  final String? posId;
  final String? customerId;
  final String? userId;
  final String? storeId;
  final List<SaleCreateItemRequest> items;

  const SaleCreateRequest({
    required this.date,
    required this.totalAmount,
    required this.paymentMethod,
    required this.items,
    required this.userId,
    this.posId,
    this.customerId,
    this.storeId,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'total_amount': totalAmount,
        'payment_method': paymentMethod,
        if (posId != null) 'pos_id': posId,
        if (customerId != null) 'customer_id': customerId,
        if (storeId != null) 'store_id': storeId,
        if (userId != null) 'user_id': userId,
        'items': items.map((e) => e.toJson()).toList(),
      };
}


