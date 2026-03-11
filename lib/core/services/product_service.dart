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
    final result = await getAllProductsWithProgress(perPage: perPage);
    return result.items;
  }

  Future<ProductsSyncResult> getAllProductsWithProgress({
    int perPage = 50,
    void Function(ProductsSyncProgress progress)? onProgress,
  }) async {
    var page = 1;
    final all = <ProductModel>[];
    var totalFromMeta = 0;
    var lastKnownPage = 1;

    while (true) {
      final pageResult = await _getProductsPage(page: page, perPage: perPage);
      lastKnownPage = pageResult.lastPage;
      totalFromMeta = pageResult.total;

      all.addAll(pageResult.items);
      onProgress?.call(
        ProductsSyncProgress(
          currentPage: pageResult.currentPage,
          lastPage: pageResult.lastPage,
          loadedItems: all.length,
          totalItems: pageResult.total,
        ),
      );

      if (pageResult.currentPage >= pageResult.lastPage) break;
      page += 1;
    }

    return ProductsSyncResult(
      items: all,
      totalItems: totalFromMeta,
      lastPage: lastKnownPage,
    );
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

  Future<int> syncProductsToHive({
    int perPage = 200,
    void Function(ProductsSyncProgress progress)? onProgress,
  }) async {
    final result = await getAllProductsWithProgress(
      perPage: perPage,
      onProgress: onProgress,
    );
    await saveProductsToHive(result.items);
    return result.items.length;
  }
}

class ProductsSyncProgress {
  final int currentPage;
  final int lastPage;
  final int loadedItems;
  final int totalItems;

  const ProductsSyncProgress({
    required this.currentPage,
    required this.lastPage,
    required this.loadedItems,
    required this.totalItems,
  });

  double get pageProgress {
    if (lastPage <= 0) return 0;
    final ratio = currentPage / lastPage;
    return ratio.clamp(0.0, 1.0);
  }
}

class ProductsSyncResult {
  final List<ProductModel> items;
  final int totalItems;
  final int lastPage;

  const ProductsSyncResult({
    required this.items,
    required this.totalItems,
    required this.lastPage,
  });
}
