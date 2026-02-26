import 'package:dio/dio.dart';
import 'package:leemon_mobile/core/models/sale_create_model.dart';
import 'package:leemon_mobile/core/models/sale_create_response.dart';

class SalesService {
  final Dio _dio;

  SalesService(this._dio);

  Future<SaleCreateResponse> createSale({
    required SaleCreateRequest body,
  }) async {
    if (body.items.isEmpty) {
      throw ArgumentError('Sale items is empty');
    }

    try {
      final response = await _dio.post(
        '/organizations/pos/sales',
        data: body.toJson(),
      );

      final data = response.data;

      // На практике бэк может вернуть Map или (реже) String/List — проверяем строго
      if (data is! Map<String, dynamic>) {
        throw Exception(
          'Invalid createSale response format: expected Map, got ${data.runtimeType}',
        );
      }

      return SaleCreateResponse.fromJson(data);
    } on DioException {
      rethrow;
    } catch (_) {
      rethrow;
    }
  }
}
