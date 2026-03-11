import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:leemon_mobile/core/models/sale_create_response.dart';
import 'package:leemon_mobile/core/providers/storage/payment_provider.dart';
import 'package:leemon_mobile/features/home/application/payment_state.dart';
import 'package:leemon_mobile/features/payment/domain/payment_kind.dart';
import 'package:leemon_mobile/features/payment/presentation/widgets/payment_sheet/services/payment_sheet_sale_service.dart';
import 'package:leemon_mobile/features/payment/presentation/widgets/payment_sheet/ui/payment_sheet_widgets.dart';
import 'package:leemon_mobile/shared/widgets/amount_format.dart';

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
    return Navigator.of(context, rootNavigator: true).push<SaleCreateData>(
      PageRouteBuilder<SaleCreateData>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => _PaymentPage(total: total, lines: lines),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final offsetTween = Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          );

          return SlideTransition(
            position: offsetTween.animate(curved),
            child: child,
          );
        },
      ),
    );
  }

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentPage extends StatelessWidget {
  const _PaymentPage({required this.total, required this.lines});

  final double total;
  final List<dynamic> lines;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6E6E6),
      body: PaymentSheet(total: total, lines: lines),
    );
  }
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  final _ctrl = TextEditingController();
  final _saleService = const PaymentSheetSaleService();
  final _kzt2 = NumberFormat('#,##0.00', 'en_US');

  bool _busy = false;
  ProviderSubscription<PaymentState>? _paymentSub;

  String _fmtKzt2(num v) => '${_kzt2.format(v).replaceAll(',', ' ')} ₸';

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

    if (token == 'C') {
      _setText('');
      return;
    }

    if (token == '.') {
      if (!t.contains('.')) {
        t = t.isEmpty ? '0.' : '$t.';
      }
      _setText(t);
      return;
    }

    t = t == '0' ? token : '$t$token';
    t = t.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    _setText(t);
  }

  Future<SaleCreateData> _createSale({required PaymentKind kind}) {
    return _saleService.createSale(
      ref: ref,
      lines: widget.lines,
      total: widget.total,
      kind: kind,
    );
  }

  @override
  Widget build(BuildContext context) {
    final payment = ref.watch(paymentControllerProvider);
    final controller = ref.read(paymentControllerProvider.notifier);

    final received = payment.received;
    final change = controller.change(widget.total);
    final canPay = controller.canPay(widget.total);

    final media = MediaQuery.of(context);
    final h = media.size.height;
    final bottomInset = media.viewInsets.bottom;
    final topInset = media.padding.top;
    final baseTheme = Theme.of(context);
    final interFamily = GoogleFonts.inter().fontFamily;
    final interTheme = baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(fontFamily: interFamily),
      primaryTextTheme: baseTheme.primaryTextTheme.apply(fontFamily: interFamily),
    );

    return Theme(
      data: interTheme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFF2F343B),
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Material(
            color: const Color(0xFFE6E6E6),
            child: Container(
              height: h,
              color: const Color(0xFFE6E6E6),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.fromLTRB(12, topInset + 10, 12, 10),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2F343B),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(9.57),
                        bottomRight: Radius.circular(9.57),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: PaymentSheetTopMiniCard(
                            label: 'К оплате',
                            value: _fmtKzt2(widget.total),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PaymentSheetTopMiniCard(
                            label: 'Сдача',
                            value: _fmtKzt2(change),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: true,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Имя покупателя',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                ),
                                PaymentSheetOutlinePillButton(
                                  text: 'ПОКУПАТЕЛЬ',
                                  onTap: _busy ? null : () {},
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            Text(
                              _fmtKzt2(received),
                              style: GoogleFonts.inter(
                                fontSize: 40,
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                                letterSpacing: 0,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 30),
                            Expanded(
                              child: PaymentSheetKeypad4x4(
                                onDigit: _busy ? (_) {} : _appendToken,
                                onClear: _busy ? null : () => _appendToken('C'),
                                onBackspace: _busy ? null : () => _appendToken('⌫'),
                                onDiscount: _busy ? null : () {},
                                onInvoice: _busy ? null : () {},
                                onWaybill: _busy ? null : () {},
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: PaymentSheetBottomWideButton(
                                    text: 'БЕЗ СДАЧИ',
                                    bg: const Color(0xFFBBBBBB),
                                    fg: Colors.white,
                                    fs: 18,
                                    height: 57.1,
                                    onTap: _busy
                                        ? null
                                        : () {
                                            controller.setKind(PaymentKind.cash);
                                            _setText(fmtEditableAmount(widget.total));
                                          },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 6,
                                  child: PaymentSheetBottomWideButton(
                                    text: 'БЕЗ НАЛИЧНЫЙ',
                                    bg: const Color(0xFFFFB300),
                                    fg: Colors.white,
                                    height: 57.1,
                                    fs: 18,
                                    leading: const PaymentSheetCardIcon(),
                                    onTap: _busy
                                        ? null
                                        : () {
                                            controller.setKind(PaymentKind.card);
                                          },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: PaymentSheetBottomWideButton(
                                    text: 'ЗАКРЫТЬ',
                                    bg: const Color(0xFFD15850),
                                    fg: Colors.white,
                                    height: 69,
                                    fs: 18,
                                    onTap: _busy ? null : () => Navigator.pop(context),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 6,
                                  child: PaymentSheetBottomWideButton(
                                    text: _busy ? 'ОПЛАТА...' : 'ОПЛАТА',
                                    bg: const Color(0xFF33CC99),
                                    fg: Colors.white,
                                    height: 69,
                                    fs: 21.26,
                                    loading: _busy,
                                    onTap: (!canPay || _busy)
                                        ? null
                                        : () async {
                                            setState(() => _busy = true);
                                            try {
                                              final sale = await _createSale(kind: payment.kind);
                                              if (!context.mounted) return;
                                              Navigator.pop(context, sale);
                                            } catch (e) {
                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text('Ошибка создания продажи: $e')),
                                              );
                                            } finally {
                                              if (mounted) setState(() => _busy = false);
                                            }
                                          },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
