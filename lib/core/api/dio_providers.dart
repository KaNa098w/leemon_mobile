import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'package:leemon_mobile/core/api/app_config.dart';
import 'package:leemon_mobile/core/api/device_id_interceptor.dart';
import 'package:leemon_mobile/core/api/device_id_store.dart';
import 'package:leemon_mobile/core/providers/storage_providers/device_id_provider.dart';
import 'package:leemon_mobile/core/providers/storage_providers/key_provider.dart'; // licenseKeyProvider
import 'package:leemon_mobile/core/api/pos_key_interceptor.dart';

final deviceIdStoreProvider = Provider<DeviceIdStore>((ref) {
  final id = ref.watch(deviceIdProvider);
  return DeviceIdStore(id);
});

final deviceIdInterceptorProvider = Provider<DeviceIdInterceptor>((ref) {
  return DeviceIdInterceptor(ref.watch(deviceIdStoreProvider));
});

final posKeyInterceptorProvider = Provider<PosKeyInterceptor>((ref) {
  return PosKeyInterceptor(() => ref.read(licenseKeyProvider)); // ✅ всегда актуальный ключ
});

final dioBaseOptionsProvider = Provider<BaseOptions>((ref) {
  return BaseOptions(
    baseUrl: AppConfig.I.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 20),
    headers: const {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  );
});

final dioProvider = Provider<Dio>((ref) {
  final options = ref.watch(dioBaseOptionsProvider);

  final deviceIdInterceptor = ref.watch(deviceIdInterceptorProvider);
  final posKeyInterceptor = ref.watch(posKeyInterceptorProvider);

  final dio = Dio(options);
  dio.interceptors.addAll([deviceIdInterceptor, posKeyInterceptor]);

  if (AppConfig.I.isDev) {
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        compact: true,
        maxWidth: 120,
      ),
    );
  }

  return dio;
});
