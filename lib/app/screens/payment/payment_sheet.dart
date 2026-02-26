// payment_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:leemon_mobile/app/screens/home/state/payment_state.dart';
import 'package:leemon_mobile/app/screens/payment/payment_kind.dart';
import 'package:leemon_mobile/core/models/sale_create_model.dart';
import 'package:leemon_mobile/core/models/sale_create_response.dart';
import 'package:leemon_mobile/core/providers/storage_providers/cachier_provider.dart';
import 'package:leemon_mobile/core/providers/storage_providers/payment_provider.dart';
import 'package:leemon_mobile/core/providers/services_providers/sales_provider.dart';
import 'package:leemon_mobile/core/providers/storage_providers/pos_terminal_provider.dart';

import '../../widgets/amount_format.dart';

class PaymentSheet extends ConsumerStatefulWidget {
  const PaymentSheet({
    super.key,
    required this.total,
    required this.lines,
    this.onPaid,
  });

  final double total;

  final List<dynamic> lines;
  final void Function(String saleId)? onPaid;

  static Future<SaleCreateData?> show(
    BuildContext context, {
    required double total,
    required List<dynamic> lines,
  }) {
    return showModalBottomSheet<SaleCreateData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PaymentSheet(total: total, lines: lines),
    );
  }

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  ProviderSubscription<PaymentState>? _paymentSub;

  @override
  void initState() {
    super.initState();

    _paymentSub = ref.listenManual<PaymentState>(
      paymentControllerProvider,
      (_, next) => _syncFromState(next),
    );
  }

  @override
  void dispose() {
    _paymentSub?.close();
    _ctrl.dispose();
    super.dispose();
  }

  // ---------------------------
  // UI helpers
  // ---------------------------

  void _syncFromState(PaymentState s) {
    final txt = fmtEditableAmount(s.received);
    if (_ctrl.text != txt) {
      _ctrl.text = txt;
      _ctrl.selection = TextSelection.collapsed(offset: txt.length);
    }
  }

  void _setText(String text) {
    _ctrl.text = text;
    _ctrl.selection = TextSelection.collapsed(offset: text.length);
    ref.read(paymentControllerProvider.notifier).setReceived(parseAmount(text));
  }

  void _appendToken(String token) {
    var t = _ctrl.text;

    if (token == '⌫') {
      if (t.isNotEmpty) t = t.substring(0, t.length - 1);
      _setText(t);
      return;
    }

    if (token == '.') {
      if (!t.contains('.')) {
        t = t.isEmpty ? '0.' : '$t.';
      }
      _setText(t);
      return;
    }

    // digit
    t = t == '0' ? token : '$t$token';
    t = t.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    _setText(t);
  }

  void _addQuick(int inc) {
    final curr = parseAmount(_ctrl.text);
    final next = curr + inc;
    _setText(fmtEditableAmount(next));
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
    // 1) если это Map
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
      // ignore: avoid_dynamic_calls
      final v = (line as dynamic).qty;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    } catch (_) {}

    try {
      // ignore: avoid_dynamic_calls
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
      // ignore: avoid_dynamic_calls
      final v = (line as dynamic).lineTotal;
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '') ?? 0;
    } catch (_) {}

    try {
      // ignore: avoid_dynamic_calls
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
      // ignore: avoid_dynamic_calls
      final v = (line as dynamic).price;
      if (v is num) return v.toDouble();
      final parsed = double.tryParse(v?.toString() ?? '');
      if (parsed != null && parsed > 0) return parsed;
    } catch (_) {}

    return qty > 0 ? (lineTotal / qty) : 0;
  }

Future<SaleCreateData> _createSale({required PaymentKind kind}) async {
  final salesService = ref.read(salesServiceProvider);

    final now = DateTime.now();
    final dateStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final terminal = ref.watch(posTerminalProvider);
    final posId = terminal?.id; // int? / String? зависит от модели
    final storeId = terminal?.storeId;
    final userId = ref.watch(cashierProvider)?.id;

    if (widget.lines.isEmpty) {
      throw Exception('Пустая корзина');
    }

    final items =
        widget.lines.map((line) {
          final productId = _getId(line);
          final qty = _getQty(line);
          final lineTotal = _getLineTotal(line);

          if (productId.isEmpty) {
            debugPrint('LINE DEBUG: type=${line.runtimeType} value=$line');
            throw Exception('Не найден product_id у позиции');
          }
          if (qty <= 0) {
            debugPrint(
              'LINE DEBUG: productId=$productId type=${line.runtimeType} value=$line',
            );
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
      totalAmount: widget.total,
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

  // ---------------------------
  // Build
  // ---------------------------

  @override
  Widget build(BuildContext context) {
    final payment = ref.watch(paymentControllerProvider);
    final controller = ref.read(paymentControllerProvider.notifier);

    final change = controller.change(widget.total);
    final canPay = controller.canPay(widget.total);

    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(18),
        ),
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        padding: const EdgeInsets.all(12),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // header
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Оплата',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _busy ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: _TopAmountBox(
                      label: 'К оплате',
                      value: widget.total,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _TopAmountBox(label: 'Сдача', value: change)),
                ],
              ),

              const SizedBox(height: 10),

              // input + payment kind
              Row(
                children: [
                  Expanded(
                    child: _BlueInput(
                      controller: _ctrl,
                      hint:
                          payment.kind == PaymentKind.cash
                              ? 'Внесено'
                              : payment.kind == PaymentKind.card
                              ? 'Сумма (необязательно)'
                              : 'Сумма (необязательно)',
                      onChanged: (v) => controller.setReceived(parseAmount(v)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _KindChip(
                    kind: PaymentKind.cash,
                    selected: payment.kind == PaymentKind.cash,
                    onTap:
                        _busy
                            ? null
                            : () => controller.setKind(PaymentKind.cash),
                  ),
                  const SizedBox(width: 8),
                  _KindChip(
                    kind: PaymentKind.card,
                    selected: payment.kind == PaymentKind.card,
                    onTap:
                        _busy
                            ? null
                            : () => controller.setKind(PaymentKind.card),
                  ),
                  const SizedBox(width: 8),
                  _KindChip(
                    kind: PaymentKind.credit,
                    selected: payment.kind == PaymentKind.credit,
                    onTap:
                        _busy
                            ? null
                            : () => controller.setKind(PaymentKind.credit),
                  ),
                ],
              ),

              if (payment.error != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    payment.error!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 10),

              // keypad + quick
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Keypad3x4(onTap: _busy ? (_) {} : _appendToken),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickGrid(onTap: _busy ? (_) {} : _addQuick),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // bottom buttons
              Row(
                children: [
                  Expanded(
                    child: _BottomButton(
                      text: 'ОТМЕНА',
                      bg: const Color(0xFFD9534F),
                      onTap: _busy ? null : () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BottomButton(
                      text: 'БЕЗ СДАЧИ',
                      bg: const Color(0xFF9CA3AF),
                      onTap:
                          _busy
                              ? null
                              : () {
                                controller.setKind(PaymentKind.cash);
                                _setText(fmtEditableAmount(widget.total));
                              },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: _BottomButton(
                      text: _busy ? 'ОПЛАТА...' : 'ОПЛАТА',
                      bg: const Color(0xFF35C28A),
                      loading: _busy,
                      onTap:
                          (!canPay || _busy)
                              ? null
                              : () async {
                                setState(() => _busy = true);
                                try {
                                  final saleId = await _createSale(
                                    kind: payment.kind,
                                  );

                                  if (!mounted) return;
                                  Navigator.pop(
                                    context,
                                    saleId,
                                  ); // ✅ закрыли sheet и вернули saleId
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Ошибка создания продажи: $e',
                                      ),
                                    ),
                                  );
                                } finally {
                                  if (mounted) setState(() => _busy = false);
                                }
                              },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== UI pieces =====

class _TopAmountBox extends StatelessWidget {
  const _TopAmountBox({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${value.toStringAsFixed(0)} ₸',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF111827),
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlueInput extends StatelessWidget {
  const _BlueInput({
    required this.controller,
    required this.onChanged,
    required this.hint,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          filled: true,
          fillColor: const Color(0xFFF3F4F6),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00A1FF), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00A1FF), width: 1),
          ),
        ),
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final PaymentKind kind;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFF111827) : Colors.white;
    final fg = selected ? Colors.white : const Color(0xFF111827);

    return SizedBox(
      height: 46,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
        ),
        child: Text(
          kind.title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ),
    );
  }
}

class _Keypad3x4 extends StatelessWidget {
  const _Keypad3x4({required this.onTap});
  final void Function(String) onTap;

  static const _rows = [
    ['7', '8', '9'],
    ['4', '5', '6'],
    ['1', '2', '3'],
    ['.', '0', '⌫'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final r in _rows) ...[
          Row(
            children: [
              for (int i = 0; i < r.length; i++) ...[
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: TextButton(
                      onPressed: () => onTap(r[i]),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF8F8F8F),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        r[i],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
                if (i != r.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _QuickGrid extends StatelessWidget {
  const _QuickGrid({required this.onTap});
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    Widget btn(String text, int value) {
      return SizedBox(
        height: 52,
        child: TextButton(
          onPressed: () => onTap(value),
          style: TextButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF111827),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: btn('+200', 200)),
            const SizedBox(width: 8),
            Expanded(child: btn('+500', 500)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: btn('+1 000', 1000)),
            const SizedBox(width: 8),
            Expanded(child: btn('+2 000', 2000)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: btn('+5 000', 5000)),
            const SizedBox(width: 8),
            Expanded(child: btn('+10 000', 10000)),
          ],
        ),
      ],
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.text,
    required this.bg,
    required this.onTap,
    this.loading = false,
  });

  final String text;
  final Color bg;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child:
            loading
                ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                : Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .4,
                  ),
                ),
      ),
    );
  }
}
