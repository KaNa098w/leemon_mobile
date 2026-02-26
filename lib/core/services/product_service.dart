import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:leemon_mobile/core/models/product_response.dart';

class ProductService {
  final Dio _dio;

  ProductService(this._dio);

  /// Запрос ОДНОЙ страницы с бэка (Laravel-пагинация).
  Future<PaginatedProducts> getProducts({
    int page = 1,
    int perPage = 50,
    required String key,
  }) {
    return _getProductsPage(page: page, perPage: perPage);
  }

  /// Внутренний метод, получающий одну страницу.
  Future<PaginatedProducts> _getProductsPage({
    required int page,
    required int perPage,
  }) async {
    try {
      final response = await _dio.get(
        '/organizations/pos/products',
        queryParameters: {
          'page': page,
          'per_page': perPage, // если параметр другой — поменяй
        },
      );

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw Exception(
          'Invalid products response format: expected Map, got ${data.runtimeType}',
        );
      }

      final rawList = data['data'];
      if (rawList is! List) {
        throw Exception(
          'Invalid products "data" format: expected List, got ${rawList.runtimeType}',
        );
      }

      final items =
          rawList.map((e) {
            if (e is! Map) {
              throw Exception('Product item is not a Map: ${e.runtimeType}');
            }
            return ProductModel.fromJson(Map<String, dynamic>.from(e));
          }).toList();

      final meta = data['meta'] as Map<String, dynamic>? ?? const {};

      final currentPage = (meta['current_page'] as num?)?.toInt() ?? page;
      final lastPage = (meta['last_page'] as num?)?.toInt() ?? currentPage;
      final total = (meta['total'] as num?)?.toInt() ?? items.length;
      final perPageMeta = (meta['per_page'] as num?)?.toInt() ?? perPage;

      return PaginatedProducts(
        items: items,
        currentPage: currentPage,
        lastPage: lastPage,
        total: total,
        perPage: perPageMeta,
      );
    } on DioException {
      rethrow;
    } catch (_) {
      rethrow;
    }
  }

  /// Получить ВСЕ продукты со всех страниц.
  /// Используем для синка в Hive.
  Future<List<ProductModel>> getAllProducts({int perPage = 50}) async {
    var page = 1;
    final all = <ProductModel>[];

    while (true) {
      final pageResult = await _getProductsPage(page: page, perPage: perPage);

      all.addAll(pageResult.items);

      if (pageResult.currentPage >= pageResult.lastPage) break;
      page += 1;
    }

    return all;
  }

  Future<void> saveProductsToHive(List<ProductModel> items) async {
    final box = Hive.box('products_box'); // Box<dynamic>
    await box.clear();

    // ключ — id/штрихкод/индекс (выбери стабильный)
    for (final p in items) {
      final k =
          (p.id?.isNotEmpty == true)
              ? p.id!
              : (p.barcode?.isNotEmpty == true)
              ? p.barcode!
              : p.name; // fallback, лучше придумать стабильнее

      await box.put(k, p.toJson());
    }
  }

  bool hasCachedProducts() {
    final box = Hive.box('products_box');
    return box.isNotEmpty;
  }

  Future<int> syncProductsToHive({int perPage = 200}) async {
    final products = await getAllProducts(perPage: perPage);
    await saveProductsToHive(products);
    return products.length;
  }
}
