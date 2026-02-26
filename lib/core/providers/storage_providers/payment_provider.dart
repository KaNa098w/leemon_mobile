import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:leemon_mobile/app/screens/payment/payment_kind.dart';
import 'package:leemon_mobile/app/screens/home/state/payment_state.dart';

final paymentControllerProvider =
    StateNotifierProvider<PaymentController, PaymentState>((ref) {
  return PaymentController();
});

class PaymentController extends StateNotifier<PaymentState> {
  PaymentController()
      : super(
          const PaymentState(
            kind: PaymentKind.cash,
            received: 0,
            paying: false,
            error: null,
          ),
        );

  void setKind(PaymentKind kind) {
    state = state.copyWith(kind: kind, error: null);
  }

  void setReceived(double value) {
    double v = value.isNaN || value.isInfinite ? 0 : value;
    state = state.copyWith(received: v < 0 ? 0 : v, error: null);
  }

  double change(double total) {
    if (state.kind != PaymentKind.cash) return 0;
    final diff = state.received - total;
    return diff > 0 ? diff : 0;
  }

  bool canPay(double total) {
    if (total <= 0) return false;

    // для cash — нужно чтобы внесено >= total
    if (state.kind == PaymentKind.cash) {
      return state.received >= total;
    }

    // для card/credit — можно без суммы внесено
    return true;
  }

  void setError(String? message) {
    state = state.copyWith(error: message);
  }

  Future<T> guard<T>(Future<T> Function() action) async {
    state = state.copyWith(paying: true, error: null);
    try {
      final res = await action();
      state = state.copyWith(paying: false);
      return res;
    } catch (e) {
      state = state.copyWith(paying: false, error: e.toString());
      rethrow;
    }
  }

  void reset() {
    state = const PaymentState(
      kind: PaymentKind.cash,
      received: 0,
      paying: false,
      error: null,
    );
  }
}
