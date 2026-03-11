import 'package:leemon_mobile/features/payment/domain/payment_kind.dart';

class PaymentState {
  final PaymentKind kind;
  final double received;
  final bool paying;
  final String? error;

  const PaymentState({
    required this.kind,
    required this.received,
    required this.paying,
    required this.error,
  });

  PaymentState copyWith({
    PaymentKind? kind,
    double? received,
    bool? paying,
    String? error,
  }) {
    return PaymentState(
      kind: kind ?? this.kind,
      received: received ?? this.received,
      paying: paying ?? this.paying,
      error: error,
    );
  }
}
