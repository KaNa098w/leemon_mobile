import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:leemon_mobile/app/widgets/pin_keypad.dart';
import 'package:leemon_mobile/core/app_router.dart';
import 'package:leemon_mobile/core/models/pos_response.dart';
import 'package:leemon_mobile/core/providers/services_providers/pos_providers.dart';
import 'package:leemon_mobile/core/providers/storage_providers/cachier_provider.dart';
import 'package:leemon_mobile/core/providers/services_providers/product_provider.dart';
import 'package:leemon_mobile/core/providers/storage_providers/pos_terminal_provider.dart';
import 'package:leemon_mobile/core/theme_colors.dart';

class CashierLoginPage extends ConsumerStatefulWidget {
  const CashierLoginPage({super.key});

  @override
  ConsumerState<CashierLoginPage> createState() => _CashierLoginPageState();
}

class _CashierLoginPageState extends ConsumerState<CashierLoginPage> {
  String _pin = '';
  String? _error;

  Future<void> _submit() async {
    final cashier = ref.read(cashierProvider);
    if (cashier == null) return;

    if (_pin.length != 4) {
      setState(() => _error = 'Введите 4 цифры');
      return;
    }

    if (_pin != cashier.pinCode) {
      setState(() {
        _error = 'Неверный PIN-код';
        _pin = '';
      });
      return;
    }

    setState(() {
      _error = null;
    });

    try {
      // 1) Сначала грузим POS терминал и сохраняем в SharedPreferences через provider
      final posService = ref.read(posTerminalServiceProvider);

      final posResp = await posService.getPosTerminal();

      // TODO: подставь правильное поле из PosTerminalResponse
      // Примеры:
      // final terminal = posResp.data;
      // final terminal = posResp.payload;
      // final terminal = posResp.terminal;
      final PosTerminalModel terminal = posResp.data; // <-- ЗАМЕНИ НА СВОЁ

      await ref.read(posTerminalProvider.notifier).setTerminal(terminal);

      // 2) Загружаем товары только если кэш пустой
      final productService = ref.read(productServiceProvider);
      if (!productService.hasCachedProducts()) {
        await productService.syncProductsToHive(perPage: 200);
      }

      if (!mounted) return;
      context.goNamed(AppRouter.mainName);
    } on DioException {
      if (!mounted) return;
      setState(() => _error = 'Ошибка загрузки данных (POS/товары)');
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Не удалось сохранить данные');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cashier = ref.watch(cashierProvider);

    if (cashier == null) {
      return const Scaffold(
        body: Center(
          child: Text('Кассир не найден. Пройдите активацию заново.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: ThemeColors.grey10,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 520),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage:
                      (cashier.avatar != null && cashier.avatar!.isNotEmpty)
                          ? NetworkImage(cashier.avatar!)
                          : null,
                  child:
                      (cashier.avatar == null || cashier.avatar!.isEmpty)
                          ? const Icon(
                            Icons.person,
                            size: 34,
                            color: ThemeColors.darkGrey,
                          )
                          : null,
                ),
                const SizedBox(height: 14),

                // Name
                Text(
                  cashier.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1C1E),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Кассир',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),

                const SizedBox(height: 18),

                // Error
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                ],

                // Custom keypad + dots
                PinKeypad(
                  pin: _pin,
                  length: 4,
                  onChanged:
                      (v) => setState(() {
                        _pin = v;
                        _error = null;
                      }),
                  onCompleted: _submit, // auto submit at 4 digits
                ),

                // const SizedBox(height: 25),

                // SizedBox(
                //   width: double.infinity,
                //   height: 60,
                //   child: ElevatedButton(
                //     onPressed: _submit,
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: ThemeColors.darkGrey,
                //       foregroundColor: Colors.white,
                //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                //       elevation: 0,
                //     ),
                //     child: const Text(
                //       'Войти',
                //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                //     ),
                //   ),
                // ),

                // const SizedBox(height: 10),

                // SizedBox(
                //   width: double.infinity,
                //   height: 48,
                //   child: OutlinedButton(
                //     onPressed: () async {
                //       await ref.read(cashierProvider.notifier).clear();
                //       if (!mounted) return;
                //       context.goNamed(AppRouter.keyName); // <-- поменяй на свой name
                //     },
                //     style: OutlinedButton.styleFrom(
                //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                //     ),
                //     child: const Text('Сменить кассу'),
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
