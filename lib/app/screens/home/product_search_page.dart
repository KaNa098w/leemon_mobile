import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/core/models/product_response.dart';
import 'package:leemon_mobile/core/providers/storage_providers/pos_cart_provider.dart';
import 'package:leemon_mobile/core/providers/storage_providers/pos_ticket_provider.dart';
import 'package:leemon_mobile/core/providers/storage_providers/product_hive_provider.dart';

import 'package:leemon_mobile/core/theme_colors.dart';

class ProductSearchPage extends ConsumerStatefulWidget {
  const ProductSearchPage({super.key});

  @override
  ConsumerState<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends ConsumerState<ProductSearchPage> {
  final _ctrl = TextEditingController();
  Timer? _debounce;

  List<Map<String, dynamic>> _results = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () => _search(v));
  }

  void _search(String v) {
    final box = ref.read(productsBoxProvider);

    // ✅ print каждый раз при поиске
    debugPrint('HIVE products_box count = ${box.length}');

    final q = v.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _results = []);
      return;
    }

    final out = <Map<String, dynamic>>[];

    for (final k in box.keys) {
      final raw = box.get(k);
      if (raw is! Map) continue;

      final m = Map<String, dynamic>.from(raw);

      final name = (m['name'] ?? '').toString().toLowerCase();
      final barcode = (m['barcode'] ?? '').toString().toLowerCase();
      final localBarcode = (m['local_barcode'] ?? '').toString().toLowerCase();

      if (name.contains(q) || barcode.contains(q) || localBarcode.contains(q)) {
        out.add(m);
        if (out.length >= 60) break; // ограничим
      }
    }

    setState(() => _results = out);
    debugPrint('SEARCH "$q" -> ${out.length}');
  }

  void _select(Map<String, dynamic> json) {
    final p = ProductModel.fromJson(json);
    ref.read(posTicketsProvider.notifier).addProductToActive(p);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final box = ref.watch(productsBoxProvider);

    return Scaffold(
      backgroundColor: ThemeColors.grey2,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Поиск товаров (в Hive: ${box.length})',
            border: InputBorder.none,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: _results.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final p = _results[i];
          final name = (p['name'] ?? '').toString();
          final barcode = (p['barcode'] ?? '').toString();
          final price = (p['selling_price'] ?? 0).toString();

          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _select(p),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: ThemeColors.grey10,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.inventory_2_outlined, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            barcode.isEmpty ? '—' : 'Штрихкод: $barcode',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$price ₸',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
