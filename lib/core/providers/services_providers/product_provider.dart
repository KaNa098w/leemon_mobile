import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:leemon_mobile/core/api/dio_providers.dart';
import 'package:leemon_mobile/core/services/product_service.dart';

final productServiceProvider = Provider<ProductService>((ref) {
  final dio = ref.watch(dioProvider);
  return ProductService(dio);
});
