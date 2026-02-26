class CashierProfile {
  const CashierProfile({
    required this.id,
    required this.name,
    required this.pinCode,
    this.email,
    this.avatar,
  });

  final String id;
  final String name;
  final String pinCode; // 4 digits
  final String? email;
  final String? avatar;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'pin_code': pinCode,
        'email': email,
        'avatar': avatar,
      };

  factory CashierProfile.fromJson(Map<String, dynamic> json) {
    return CashierProfile(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      pinCode: (json['pin_code'] ?? '').toString(),
      email: json['email']?.toString(),
      avatar: json['avatar']?.toString(),
    );
  }
}
