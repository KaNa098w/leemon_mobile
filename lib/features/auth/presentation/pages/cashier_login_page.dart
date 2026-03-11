import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:leemon_mobile/features/auth/presentation/widgets/pin_keypad.dart';
import 'package:leemon_mobile/app/routing/app_router.dart';
import 'package:leemon_mobile/core/providers/storage/cashier_provider.dart';
import 'package:leemon_mobile/core/providers/storage/key_provider.dart';
import 'package:leemon_mobile/core/providers/storage/pos_terminal_provider.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';

class CashierLoginPage extends ConsumerStatefulWidget {
  const CashierLoginPage({super.key});

  @override
  ConsumerState<CashierLoginPage> createState() => _CashierLoginPageState();
}

class _CashierLoginPageState extends ConsumerState<CashierLoginPage> {
  String _pin = '';
  String? _error;
  int _avatarTapCount = 0;
  bool _isResetDialogOpen = false;
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (_isSubmitting) return;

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
      _isSubmitting = true;
    });

    if (!mounted) return;
    context.goNamed(AppRouter.postPinLoadingName);
  }

  Future<void> _onAvatarTap() async {
    if (_isResetDialogOpen) return;

    final nextCount = _avatarTapCount + 1;
    if (nextCount < 10) {
      setState(() => _avatarTapCount = nextCount);
      return;
    }

    setState(() {
      _avatarTapCount = 0;
      _isResetDialogOpen = true;
    });

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Очистить все данные?'),
          content: const Text(
            'Будут удалены ключ, кассир, терминал и кэш товаров. Продолжить?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Очистить'),
            ),
          ],
        );
      },
    );

    if (mounted) {
      setState(() => _isResetDialogOpen = false);
    }

    if (shouldClear == true) {
      await _clearAllDataAndGoToKey();
    }
  }

  Future<void> _clearAllDataAndGoToKey() async {
    await ref.read(cashierProvider.notifier).clear();
    await ref.read(posTerminalProvider.notifier).clear();
    await ref.read(licenseKeyProvider.notifier).clearKey();

    if (Hive.isBoxOpen('products_box')) {
      await Hive.box('products_box').clear();
    }

    if (!mounted) return;
    context.goNamed(AppRouter.keyName);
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar
              GestureDetector(
                onTap: _onAvatarTap,
                behavior: HitTestBehavior.opaque,
                child: CircleAvatar(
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
                onChanged: (v) {
                  if (_isSubmitting) return;
                  setState(() {
                    _pin = v;
                    _error = null;
                  });
                },
                onCompleted: _isSubmitting ? null : _submit,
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
    );
  }
}
