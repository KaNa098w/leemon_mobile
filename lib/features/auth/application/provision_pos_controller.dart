import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/core/api/api_error.dart';
import 'package:leemon_mobile/core/api/dio_error_mapper.dart';
import 'package:leemon_mobile/core/providers/storage/key_provider.dart'; 
import 'package:leemon_mobile/core/models/cashier_profile_response.dart';
import 'package:leemon_mobile/core/providers/services/auth_provider.dart'; 
import 'package:leemon_mobile/core/models/pos_provision_response.dart';
import 'package:leemon_mobile/core/providers/storage/cashier_provider.dart'; 

final provisionPosControllerProvider = AutoDisposeAsyncNotifierProvider<
  ProvisionPosController,
  PosProvisionResponse?
>(ProvisionPosController.new);

class ProvisionPosController
    extends AutoDisposeAsyncNotifier<PosProvisionResponse?> {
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
      final service = ref.read(authServiceProvider);
      final res = await service.provisionPos(key: safeKey);

      final users = res.users; 
      if (users.isEmpty) {
        throw ApiError(message: 'Кассир не найден');
      }

      final u = users.first;

      final profile = CashierProfile(
        id: u.id,
        name: u.name,
        pinCode:
            u.pinCode, 
        email: u.emailAddress,
        avatar: u.avatar,
      );

      await ref.read(cashierProvider.notifier).setCashier(profile);
      await ref.read(licenseKeyProvider.notifier).saveKey(safeKey);

      state = AsyncData(res);
    } catch (e) {
      state = AsyncError(mapDioError(e), StackTrace.current);
    }
  }
}
