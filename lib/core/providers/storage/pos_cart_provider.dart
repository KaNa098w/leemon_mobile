import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/features/home/domain/pos_cart_models.dart';
import 'package:leemon_mobile/core/models/product_response.dart';

final posCartProvider =
    StateNotifierProvider<PosCartController, List<PosCartLine>>((ref) {
      return PosCartController();
    });

class PosCartController extends StateNotifier<List<PosCartLine>> {
  PosCartController() : super(const []);

  void addProduct(ProductModel p, {int qty = 1}) {
    final id = p.id ?? p.barcode ?? p.name; // fallback
    final idx = state.indexWhere((e) => e.id == id);

    final price = p.sellingPrice;
    final unit = p.measurementUnit;

    if (idx >= 0) {
      final cur = state[idx];
      final updated = cur.copyWith(qty: cur.qty + qty);
      state = [...state]..[idx] = updated;
    } else {
      state = [
        ...state,
        PosCartLine(
          id: id,
          name: p.name,
          unit: unit,
          price: price,
          qty: qty,
          barcode: p.barcode ?? p.localBarcode,
        ),
      ];
    }
  }

  void inc(String id) {
    final idx = state.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final cur = state[idx];
    state = [...state]..[idx] = cur.copyWith(qty: cur.qty + 1);
  }

  void dec(String id) {
    final idx = state.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final cur = state[idx];
    final nextQty = cur.qty - 1;
    if (nextQty <= 0) {
      remove(id);
      return;
    }
    state = [...state]..[idx] = cur.copyWith(qty: nextQty);
  }

  void remove(String id) {
    state = state.where((e) => e.id != id).toList(growable: false);
  }

  void clear() => state = const [];
}

final posCartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(posCartProvider);
  return items.fold<double>(0, (sum, e) => sum + e.lineTotal);
});

final posCartCountProvider = Provider<int>((ref) {
  final items = ref.watch(posCartProvider);
  return items.fold<int>(0, (sum, e) => sum + e.qty);
});
