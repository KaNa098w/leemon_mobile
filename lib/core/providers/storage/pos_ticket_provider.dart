import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/features/home/domain/pos_cart_models.dart';
import 'package:leemon_mobile/core/models/pos_ticket_models.dart';
import 'package:leemon_mobile/core/models/product_response.dart';

class PosTicketsState {
  final List<PosTicket> tickets;
  final String activeTicketId;
  final int nextNumber;

  const PosTicketsState({
    required this.tickets,
    required this.activeTicketId,
    required this.nextNumber,
  });

  PosTicket get active => tickets.firstWhere((t) => t.id == activeTicketId);

  PosTicketsState copyWith({
    List<PosTicket>? tickets,
    String? activeTicketId,
    int? nextNumber,
  }) {
    return PosTicketsState(
      tickets: tickets ?? this.tickets,
      activeTicketId: activeTicketId ?? this.activeTicketId,
      nextNumber: nextNumber ?? this.nextNumber,
    );
  }

  static PosTicketsState initial() {
    final first = PosTicket(id: '1', number: 1, lines: const []);
    return PosTicketsState(
      tickets: [first],
      activeTicketId: first.id,
      nextNumber: 2,
    );
  }
}

final posTicketsProvider =
    StateNotifierProvider<PosTicketsController, PosTicketsState>((ref) {
      return PosTicketsController();
    });

class PosTicketsController extends StateNotifier<PosTicketsState> {
  PosTicketsController() : super(PosTicketsState.initial());

  // --- tabs
  void selectTicket(String id) {
    if (id == state.activeTicketId) return;
    state = state.copyWith(activeTicketId: id);
  }

  String createTicket({bool makeActive = true}) {
    final id = state.nextNumber.toString(); // simple id
    final t = PosTicket(id: id, number: state.nextNumber, lines: const []);

    final nextTickets = [...state.tickets, t];
    state = state.copyWith(
      tickets: nextTickets,
      nextNumber: state.nextNumber + 1,
      activeTicketId: makeActive ? id : state.activeTicketId,
    );

    return id;
  }

  // --- cart ops (внутри активного чека)

  void clearActiveTicket() {
    _updateActiveLines((_) => const []);
  }

  void addProductToActive(ProductModel p, {int qty = 1}) {
    _updateActiveLines((lines) {
      final pid = p.id ?? p.barcode ?? p.name;
      final idx = lines.indexWhere((e) => e.id == pid);

      final price = p.sellingPrice;
      final unit = p.measurementUnit;

      if (idx >= 0) {
        final cur = lines[idx];
        final upd = cur.copyWith(qty: cur.qty + qty);
        return [...lines]..[idx] = upd;
      }

      return [
        ...lines,
        PosCartLine(
          id: pid,
          name: p.name,
          unit: unit,
          price: price,
          qty: qty,
          barcode: p.barcode ?? p.localBarcode,
        ),
      ];
    });
  }

  void removeTicket(String id) {
    if (state.tickets.length <= 1) return;

    final idx = state.tickets.indexWhere((t) => t.id == id);
    if (idx < 0) return;

    final next = [...state.tickets]..removeAt(idx);

    var nextActive = state.activeTicketId;
    if (nextActive == id) {
      final newIdx = (idx - 1).clamp(0, next.length - 1);
      nextActive = next[newIdx].id;
    }

    state = state.copyWith(tickets: next, activeTicketId: nextActive);
  }

  // --- cart ops (внутри активного чека)

  void incLine(String lineId) => _updateActiveLines((lines) {
    final idx = lines.indexWhere((e) => e.id == lineId);
    if (idx < 0) return lines;
    final cur = lines[idx];
    return [...lines]..[idx] = cur.copyWith(qty: cur.qty + 1);
  });

  void decLine(String lineId) => _updateActiveLines((lines) {
    final idx = lines.indexWhere((e) => e.id == lineId);
    if (idx < 0) return lines;
    final cur = lines[idx];
    final nextQty = cur.qty - 1;
    if (nextQty <= 0) {
      return lines.where((e) => e.id != lineId).toList(growable: false);
    }
    return [...lines]..[idx] = cur.copyWith(qty: nextQty);
  });

  void removeLine(String lineId) => _updateActiveLines((lines) {
    return lines.where((e) => e.id != lineId).toList(growable: false);
  });

  void _updateActiveLines(
    List<PosCartLine> Function(List<PosCartLine>) mutate,
  ) {
    final tickets = state.tickets;
    final activeId = state.activeTicketId;

    final idx = tickets.indexWhere((t) => t.id == activeId);
    if (idx < 0) return;

    final t = tickets[idx];
    final nextLines = mutate(t.lines);

    final nextTicket = t.copyWith(lines: nextLines);
    final nextTickets = [...tickets]..[idx] = nextTicket;

    state = state.copyWith(tickets: nextTickets);
  }
}

final activeTicketProvider = Provider<PosTicket>((ref) {
  return ref.watch(posTicketsProvider).active;
});

final activeTicketTotalProvider = Provider<double>((ref) {
  return ref.watch(activeTicketProvider).total;
});
