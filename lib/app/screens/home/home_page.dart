import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:leemon_mobile/app/screens/home/product_search_page.dart';
import 'package:leemon_mobile/app/screens/home/widgets/fake_search_field.dart';
import 'package:leemon_mobile/app/screens/home/widgets/qty_stepper.dart';
import 'package:leemon_mobile/app/screens/home/widgets/receipt_flow.dart';
import 'package:leemon_mobile/app/screens/payment/payment_bottom_bar.dart';
import 'package:leemon_mobile/app/screens/payment/payment_sheet.dart';
import 'package:leemon_mobile/app/widgets/top_bar.dart';
import 'package:leemon_mobile/core/app_router.dart';
import 'package:leemon_mobile/core/providers/storage_providers/cachier_provider.dart';
import 'package:leemon_mobile/core/providers/storage_providers/pos_ticket_provider.dart';
import 'package:leemon_mobile/core/theme_colors.dart';

class HomePlaceholderPage extends ConsumerStatefulWidget {
  const HomePlaceholderPage({super.key});

  @override
  ConsumerState<HomePlaceholderPage> createState() =>
      _HomePlaceholderPageState();
}

class _HomePlaceholderPageState extends ConsumerState<HomePlaceholderPage> {
  final fmt = NumberFormat('#,##0', 'ru_RU');

  @override
  Widget build(BuildContext context) {
    final ticket = ref.watch(activeTicketProvider);
    final ctrl = ref.read(posTicketsProvider.notifier);

    final cart = ticket.lines;
    final total = ticket.total;

    final totalStr = fmt.format(total).replaceAll(',', ' ');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: ThemeColors.grey2,
        body: Column(
          children: [
            TopBarMobile(),

            Container(
              color: ThemeColors.grey2,
              padding: const EdgeInsets.only(
                top: 8,
                right: 12,
                left: 12,
                bottom: 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProductSearchPage(),
                          ),
                        );
                      },
                      child: IgnorePointer(child: FakeSearchField()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: Material(
                      color: ThemeColors.grey10,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => context.goNamed(AppRouter.barcodeName),
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: SvgPicture.asset(
                            'assets/svg/barcode_scanner.svg',
                            width: 12,
                            height: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 🧾 cart list (как твой CartScreen по смыслу)
            Expanded(
              child:
                  cart.isEmpty
                      ? const Center(
                        child: Text(
                          'Касса пуста',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 90),
                        itemCount: cart.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 0),
                        itemBuilder: (context, i) {
                          final item = cart[i];
                          final lineStr = fmt
                              .format(item.lineTotal)
                              .replaceAll(',', ' ');

                          return SizedBox(
                            height: 110,
                            child: Card(
                              elevation: 0,
                              color: Colors.white,
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 48.0),
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Container(
                                            width: 85,
                                            height: 85,
                                            decoration: BoxDecoration(
                                              color: ThemeColors.grey10,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.inventory_2_outlined,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8.0,
                                              horizontal: 8.0,
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  item.name,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    QtyStepper(
                                                      count: item.qty,
                                                      onAdd:
                                                          () => ctrl.incLine(
                                                            item.id,
                                                          ),
                                                      onSub:
                                                          () => ctrl.decLine(
                                                            item.id,
                                                          ),
                                                    ),
                                                    Text(
                                                      '$lineStr ₸',
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: Colors.grey,
                                      ),
                                      onPressed: () => ctrl.removeLine(item.id),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),

            PaymentBottomBar(
              leftAmountText: '$totalStr ₸',
              totalText: '$totalStr ₸',
              leftIconSvg: 'assets/svg/card.svg',
              onLeftAction: () {},
              onPay: () async {
                if (total <= 0) return;

                final linesSnapshot = List<dynamic>.from(cart);

                final sale = await PaymentSheet.show(
                  context,
                  total: total.toDouble(),
                  lines: cart,
                );

                if (!mounted) return;
                if (sale == null) return;

                ref.read(posTicketsProvider.notifier).clearActiveTicket();

                await ReceiptFlow.showSuccessDialog(
                  context,
                  onOk: () {},
                  onShowReceipt: () {
                    final receiptLines = ReceiptMapper.fromDynamicLines(
                      linesSnapshot,
                    );

                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder:
                            (_) => ReceiptPage(
                              sale: sale,
                              lines: receiptLines,
                              merchantTitle: 'Покупка',
                              merchantSubTitle: 'Чек № ${sale.number}',
                              fields: {
                                'Тип платежа': sale.paymentMethod,
                                '№ квитанции': sale.number,
                                'Идентификатор': sale.id,
                                'POS': sale.posId,
                                'Store': sale.storeId,
                              },
                            ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
