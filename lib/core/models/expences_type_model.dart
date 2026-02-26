// payment_models.dart
class ExpenseTypeModel {
  final String id;
  final String? name;
  final String? code;

  const ExpenseTypeModel({
    required this.id,
    this.name,
    this.code,
  });

  factory ExpenseTypeModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    if (id == null || id.isEmpty) {
      throw Exception('ExpenseTypeModel: missing id');
    }

    return ExpenseTypeModel(
      id: id,
      name: json['name']?.toString(),
      code: json['code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
      }..removeWhere((_, v) => v == null);
}

class CreatePaymentResponse {
  final String id;

  const CreatePaymentResponse({required this.id});
}
