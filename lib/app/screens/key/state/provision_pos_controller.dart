import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:leemon_mobile/core/api/api_error.dart';
import 'package:leemon_mobile/core/api/dio_error_mapper.dart';
import 'package:leemon_mobile/core/api/dio_providers.dart';

import 'package:leemon_mobile/core/providers/storage_providers/key_provider.dart'; // licenseKeyProvider
import 'package:leemon_mobile/core/models/cachier_profile_response.dart';
import 'package:leemon_mobile/core/providers/services_providers/auth_provider.dart'; // authServiceProvider

import 'package:leemon_mobile/core/models/pos_provision_response.dart';

// ✅ добавь эти импорты
import 'package:leemon_mobile/core/providers/storage_providers/cachier_provider.dart'; // cashierProvider

final provisionPosControllerProvider =
    AutoDisposeAsyncNotifierProvider<ProvisionPosController, PosProvisionResponse?>(
  ProvisionPosController.new,
);

class ProvisionPosController extends AutoDisposeAsyncNotifier<PosProvisionResponse?> {
  @override
  Future<PosProvisionResponse?> build() async => null;

  Future<void> run(String key) async {
    final safeKey = key.trim();

    if (safeKey.isEmpty) {
      state = AsyncError(ApiError(message: 'Введите ключ'), StackTrace.current);
      return;
    }

    state = const AsyncLoading();

    try {
      // 1) сохраняем ключ
      await ref.read(licenseKeyProvider.notifier).saveKey(safeKey);

      // 2) provision
      final service = ref.read(authServiceProvider);
      final res = await service.provisionPos(key: safeKey);

      // 3) достаём кассира (в ответе users один, берём first)
      final users = res.users; // <-- должно совпасть с твоей моделью
      if (users.isEmpty) {
        throw ApiError(message: 'Кассир не найден');
      }

      final u = users.first;

      final profile = CashierProfile(
        id: u.id,
        name: u.name,
        pinCode: u.pinCode, // если у тебя поле называется pin_code -> замени на u.pinCode/u.pin_code
        email: u.emailAddress, // если email объект {address, verified}
        avatar: u.avatar,
      );

      // 4) сохраняем кассира в провайдер (и prefs внутри него)
      await ref.read(cashierProvider.notifier).setCashier(profile);

      // 5) отдаём успех
      state = AsyncData(res);
    } catch (e) {
      state = AsyncError(mapDioError(e), StackTrace.current);
    }
  }
}
