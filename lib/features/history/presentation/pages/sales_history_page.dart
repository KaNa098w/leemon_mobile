import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';
import 'package:leemon_mobile/core/models/refund_model.dart';
import 'package:leemon_mobile/core/models/sale_model.dart';
import 'package:leemon_mobile/core/providers/services/history_provider.dart';
import 'package:leemon_mobile/core/providers/storage/key_provider.dart';
import 'package:leemon_mobile/core/services/refunds_service.dart';
import 'package:leemon_mobile/features/history/presentation/models/refund_pick.dart';
import 'package:leemon_mobile/features/history/presentation/utils/sales_history_filter.dart';
import 'package:leemon_mobile/features/history/presentation/utils/sales_history_formatters.dart';
import 'package:leemon_mobile/features/history/presentation/widgets/history_sale_card.dart';
import 'package:leemon_mobile/features/history/presentation/widgets/history_sale_item_row.dart';
import 'package:leemon_mobile/features/history/presentation/widgets/return_access_key_dialog.dart';
import 'package:leemon_mobile/features/history/presentation/widgets/sales_history_search_field.dart';

class SalesHistoryPage extends ConsumerStatefulWidget {
  const SalesHistoryPage({super.key});

  @override
  ConsumerState<SalesHistoryPage> createState() => _SalesHistoryPageState();
}

class _SalesHistoryPageState extends ConsumerState<SalesHistoryPage> {
  static const _perPage = 15;
  static const _scrollThreshold = 220.0;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final DateFormat _dateFmt = DateFormat('dd.MM.yyyy HH:mm', 'ru');
  final NumberFormat _moneyFmt = NumberFormat('#,##0', 'ru');

  final Map<String, bool> _refundLoading = {};
  final Map<String, Map<String, RefundPick>> _refundPicks = {};

  Timer? _searchDebounce;
  String _query = '';
  String? _expandedSaleId;

  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  List<SaleModel> _sales = const [];
  int _page = 1;
  int _lastPage = 1;

  bool get _canLoadMore =>
      !_loading && !_loadingMore && _page < _lastPage && _query.isEmpty;

  String get _key => (ref.read(licenseKeyProvider) ?? '').trim();

  @override
  void initState() {
    super.initState();

    _searchCtrl.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusManager.instance.primaryFocus?.unfocus();
      _loadFirst();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchCtrl.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
    _searchFocusNode.unfocus();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _query = _searchCtrl.text.trim();
        _expandedSaleId = null;
      });
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients || !_canLoadMore) return;

    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - _scrollThreshold) {
      _loadMore();
    }
  }

  Future<void> _loadFirst() async {
    final key = _key;
    if (key.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Ключ POS не найден. Пройдите активацию.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _page = 1;
      _lastPage = 1;
      _sales = const [];
      _expandedSaleId = null;
    });

    try {
      final remote = ref.read(saleRemoteDataSourceProvider);
      final res = await remote.getSales(
        key: key,
        page: 1,
        perPage: _perPage,
        sort: '-date',
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _sales = res.items;
        _page = res.currentPage;
        _lastPage = res.lastPage;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Не удалось загрузить историю: $e';
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_canLoadMore) return;

    setState(() {
      _loadingMore = true;
      _error = null;
    });

    try {
      final remote = ref.read(saleRemoteDataSourceProvider);
      final res = await remote.getSales(
        key: _key,
        page: _page + 1,
        perPage: _perPage,
        sort: '-date',
      );
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _sales = [..._sales, ...res.items];
        _page = res.currentPage;
        _lastPage = res.lastPage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _error = 'Ошибка догрузки: $e';
      });
    }
  }

  Future<void> _refreshSaleById(String saleId) async {
    try {
      final updated = await ref
          .read(saleRemoteDataSourceProvider)
          .fetchSaleById(key: _key, saleId: saleId);
      if (!mounted) return;
      final idx = _sales.indexWhere((s) => s.localId == saleId);
      if (idx < 0) return;

      setState(() {
        final next = List<SaleModel>.from(_sales);
        next[idx] = updated;
        _sales = next;
      });
    } catch (_) {
      // локальное optimistic-обновление уже применено
    }
  }

  List<SaleModel> get _visibleSales => filterSales(_sales, _query);

  String _money(num value) => '${_moneyFmt.format(value)} ₸';

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Map<String, RefundPick> _salePickMap(String saleId) {
    return _refundPicks.putIfAbsent(saleId, () => <String, RefundPick>{});
  }

  int _refundedQtyOf(SaleItemModel item) {
    final v = item.refundQuantity ?? 0;
    return v < 0 ? 0 : v;
  }

  int _availableQtyOf(SaleItemModel item) {
    final left = item.quantity - _refundedQtyOf(item);
    return left < 0 ? 0 : left;
  }

  RefundPick _ensurePick({
    required String saleId,
    required SaleItemModel item,
  }) {
    final map = _salePickMap(saleId);
    final saleItemId = item.id;
    final totalQty = item.quantity;
    final refundedQty = _refundedQtyOf(item);
    final maxQty = _availableQtyOf(item);

    final pick = map.putIfAbsent(
      saleItemId,
      () => RefundPick(
        saleItemId: saleItemId,
        productId: item.product?.id ?? item.productId,
        checked: false,
        quantity: 0,
        maxQuantity: maxQty,
        totalQuantity: totalQty,
        refundedQuantity: refundedQty,
        price: item.price,
      ),
    );

    pick.maxQuantity = maxQty;
    pick.totalQuantity = totalQty;
    pick.refundedQuantity = refundedQty;
    if (pick.productId.trim().isEmpty) {
      pick.productId = item.product?.id ?? item.productId;
    }
    pick.quantity = pick.quantity.clamp(0, maxQty);
    pick.checked = pick.quantity > 0;

    return pick;
  }

  void _toggleItem({
    required String saleId,
    required SaleItemModel item,
    required bool checked,
  }) {
    setState(() {
      final pick = _ensurePick(saleId: saleId, item: item);
      if (pick.maxQuantity <= 0) {
        pick.checked = false;
        pick.quantity = 0;
        return;
      }
      pick.checked = checked;
      if (checked) {
        if (pick.quantity <= 0) pick.quantity = 1;
        if (pick.quantity > pick.maxQuantity) pick.quantity = pick.maxQuantity;
      } else {
        pick.quantity = 0;
      }
    });
  }

  void _changeQty({
    required String saleId,
    required SaleItemModel item,
    required int nextQty,
  }) {
    setState(() {
      final pick = _ensurePick(saleId: saleId, item: item);
      final q = nextQty.clamp(0, pick.maxQuantity);
      pick.quantity = q;
      pick.checked = q > 0;
    });
  }

  int _selectedItemsCount(String saleId) {
    final map = _refundPicks[saleId];
    if (map == null) return 0;
    return map.values.where((e) => e.checked && e.quantity > 0).length;
  }

  num _selectedTotal(String saleId) {
    final map = _refundPicks[saleId];
    if (map == null) return 0;
    num sum = 0;
    for (final pick in map.values) {
      if (pick.checked && pick.quantity > 0) {
        sum += pick.price * pick.quantity;
      }
    }
    return sum;
  }

  bool _isRefundLoading(String saleId) => _refundLoading[saleId] == true;

  void _setRefundLoading(String saleId, bool value) {
    setState(() {
      _refundLoading[saleId] = value;
    });
  }

  void _clearPicksForSale(String saleId) {
    setState(() {
      _refundPicks.remove(saleId);
    });
  }

  int? _statusCodeOf(Object e) {
    if (e is DioException) {
      return e.response?.statusCode;
    }
    return null;
  }

  Future<void> _submitRefund(SaleModel sale) async {
    _dismissKeyboard();

    final key = _key;
    if (key.isEmpty) {
      _snack('Ключ POS не найден');
      return;
    }

    final saleId = sale.localId.trim();
    if (saleId.isEmpty) {
      _snack('saleId пустой');
      return;
    }
    if (_isRefundLoading(saleId)) return;

    final selected =
        _salePickMap(
          saleId,
        ).values.where((e) => e.checked && e.quantity > 0).toList();
    if (selected.isEmpty) {
      _snack('Выберите товары для возврата');
      return;
    }

    final returnAccessKey = await showReturnAccessKeyDialog(context);
    if (returnAccessKey == null) return;

    try {
      final payloadItems =
          selected.map((pick) {
            if (pick.productId.trim().isEmpty) {
              throw Exception(
                'product_id пустой у sale_item_id=${pick.saleItemId}',
              );
            }
            final quantity = (pick.refundedQuantity + pick.quantity).clamp(
              0,
              pick.totalQuantity,
            );
            return RefundItemPayload(
              productId: pick.productId,
              saleItemId: pick.saleItemId,
              quantity: quantity,
              price: pick.price,
            );
          }).toList();

      final totalAmount = payloadItems.fold<num>(
        0,
        (sum, item) => sum + item.price * item.quantity,
      );

      final refunds = ref.read(refundsServiceProvider);
      final existingRefundId = (sale.refund?.id ?? '').trim();
      _setRefundLoading(saleId, true);

      late final String refundId;
      if (existingRefundId.isNotEmpty) {
        refundId = await refunds.updateRefundV2(
          refundId: existingRefundId,
          saleId: saleId,
          customerId: sale.customerId,
          totalAmount: totalAmount,
          items: payloadItems,
          date: DateTime.now(),
          returnAccessKey: returnAccessKey,
        );
      } else {
        refundId = await refunds.createRefundV2(
          saleId: saleId,
          customerId: sale.customerId,
          totalAmount: totalAmount,
          items: payloadItems,
          date: DateTime.now(),
          returnAccessKey: returnAccessKey,
        );
      }

      final pickedBySaleItemId = <String, int>{
        for (final pick in selected) pick.saleItemId: pick.quantity,
      };

      _applyRefundOptimistic(
        saleId: saleId,
        refundId: refundId,
        pickedBySaleItemId: pickedBySaleItemId,
      );
      _clearPicksForSale(saleId);

      _snack(
        existingRefundId.isNotEmpty ? 'Возврат обновлен' : 'Возврат создан',
      );
      await _refreshSaleById(saleId);
    } catch (e) {
      final code = _statusCodeOf(e);
      if (code == 401) {
        _snack('Нет доступа к возврату (401)');
      } else {
        _snack('Ошибка возврата: $e');
      }
    } finally {
      if (mounted) {
        _setRefundLoading(saleId, false);
      }
    }
  }

  void _applyRefundOptimistic({
    required String saleId,
    required String refundId,
    required Map<String, int> pickedBySaleItemId,
  }) {
    final idx = _sales.indexWhere((s) => s.localId == saleId);
    if (idx < 0) return;

    final oldSale = _sales[idx];
    final nextItems =
        oldSale.items.map((item) {
          final picked = pickedBySaleItemId[item.id] ?? 0;
          if (picked <= 0) return item;

          final oldRefunded = _refundedQtyOf(item);
          final nextRefunded = (oldRefunded + picked).clamp(0, item.quantity);
          return item.copyWith(refundQuantity: nextRefunded);
        }).toList();

    final nextRefund =
        oldSale.refund == null
            ? RefundModel.minimal(
              id: refundId,
              saleId: oldSale.localId,
              posId: oldSale.posId,
              storeId: oldSale.storeId,
              accountId: oldSale.accountId,
            )
            : oldSale.refund!.copyWith(id: refundId);

    setState(() {
      final nextSales = List<SaleModel>.from(_sales);
      nextSales[idx] = oldSale.copyWith(items: nextItems, refund: nextRefund);
      _sales = nextSales;
    });
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'Ошибка', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadFirst,
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleCard(SaleModel sale) {
    final saleId = sale.localId;
    final expanded = _expandedSaleId == saleId;
    final isReturned = (sale.refund?.id ?? '').trim().isNotEmpty;
    final selectedCount = _selectedItemsCount(saleId);
    final selectedTotal = _selectedTotal(saleId);
    final refundLoading = _isRefundLoading(saleId);

    return HistorySaleCard(
      saleNumber: saleNumber(sale),
      saleDate: _dateFmt.format(sale.date.toLocal()),
      saleAmount: _money(sale.totalAmount),
      isReturned: isReturned,
      expanded: expanded,
      selectedCount: selectedCount,
      selectedTotal: _money(selectedTotal),
      refundLoading: refundLoading,
      onToggleExpand: () {
        _dismissKeyboard();
        setState(() {
          _expandedSaleId = expanded ? null : saleId;
        });
      },
      onSubmitRefund: () => _submitRefund(sale),
      items: [
        for (final item in sale.items)
          HistorySaleItemRow(
            item: item,
            pick: _salePickMap(saleId)[item.id],
            maxQty: _availableQtyOf(item),
            refundedQty: _refundedQtyOf(item),
            money: _money,
            onToggle:
                (checked) =>
                    _toggleItem(saleId: saleId, item: item, checked: checked),
            onChangeQty:
                (q) => _changeQty(saleId: saleId, item: item, nextQty: q),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleSales = _visibleSales;

    return Scaffold(
      backgroundColor: ThemeColors.grey2,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: ThemeColors.darkGrey,
        foregroundColor: Colors.white,
        title: const Text('История продаж'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed:
                _loading
                    ? null
                    : () {
                      _dismissKeyboard();
                      _loadFirst();
                    },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _dismissKeyboard,
        child: Column(
          children: [
            SalesHistorySearchField(
              controller: _searchCtrl,
              focusNode: _searchFocusNode,
              showClear: _searchCtrl.text.isNotEmpty,
              onClear: () {
                _searchCtrl.clear();
                _dismissKeyboard();
                setState(() {
                  _query = '';
                  _expandedSaleId = null;
                });
              },
            ),
            Expanded(
              child:
                  _loading
                      ? const Center(child: CircularProgressIndicator())
                      : (_error != null && _sales.isEmpty)
                      ? _buildError()
                      : visibleSales.isEmpty
                      ? Center(
                        child: Text(
                          _query.isEmpty
                              ? 'История продаж пока пуста'
                              : 'По вашему запросу ничего не найдено',
                        ),
                      )
                      : ListView.separated(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: visibleSales.length + (_loadingMore ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          if (_loadingMore && index == visibleSales.length) {
                            return const Padding(
                              padding: EdgeInsets.all(14),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return _buildSaleCard(visibleSales[index]);
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
