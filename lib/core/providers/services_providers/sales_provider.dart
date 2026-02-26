import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:leemon_mobile/core/api/dio_providers.dart';
import 'package:leemon_mobile/core/services/sales_service.dart';

final salesServiceProvider = Provider<SalesService>((ref) {
  final dio = ref.watch(dioProvider);
  return SalesService(dio);
});
