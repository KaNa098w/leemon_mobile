import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/core/api/dio_providers.dart';
import 'package:leemon_mobile/core/services/payment_service.dart';
import 'package:leemon_mobile/core/services/refunds_service.dart';

final saleRemoteDataSourceProvider = Provider<SaleRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return SaleRemoteDataSource(dio);
});

final refundsServiceProvider = Provider<RefundsService>((ref) {
  final dio = ref.watch(dioProvider);
  return RefundsService(dio);
});
