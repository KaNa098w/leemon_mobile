class SaleCreateResponse {
  final SaleCreateData data;

  SaleCreateResponse({required this.data});

  factory SaleCreateResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    if (raw is! Map<String, dynamic>) {
      throw Exception('Invalid createSale response: "data" is not Map');
    }
    return SaleCreateResponse(data: SaleCreateData.fromJson(raw));
  }
}

class SaleCreateData {
  final String id;
  final String date;
  final int totalAmount;
  final String paymentMethod;
  final String posId;
  final String? customerId;
  final String storeId;
  final String accountId;
  final String number;

  SaleCreateData({
    required this.id,
    required this.date,
    required this.totalAmount,
    required this.paymentMethod,
    required this.posId,
    required this.customerId,
    required this.storeId,
    required this.accountId,
    required this.number,
  });

  factory SaleCreateData.fromJson(Map<String, dynamic> json) {
    return SaleCreateData(
      id: (json['id'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      totalAmount: json['total_amount'] as int? ?? 0,
      paymentMethod: (json['payment_method'] ?? '').toString(),
      posId: (json['pos_id'] ?? '').toString(),
      customerId: json['customer_id']?.toString(),
      storeId: (json['store_id'] ?? '').toString(),
      accountId: (json['account_id'] ?? '').toString(),
      number: (json['number'] ?? '').toString(),
    );
  }
}
