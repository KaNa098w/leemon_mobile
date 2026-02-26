import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leemon_mobile/app/screens/key/state/provision_pos_controller.dart';
import 'package:leemon_mobile/core/api/api_error.dart';
import 'package:leemon_mobile/core/app_router.dart';
import 'package:leemon_mobile/core/providers/storage_providers/key_provider.dart';
import 'package:leemon_mobile/core/theme_colors.dart';

class LicenseKeyPage extends ConsumerStatefulWidget {
  const LicenseKeyPage({super.key});

  @override
  ConsumerState<LicenseKeyPage> createState() => _LicenseKeyPageState();
}

class _LicenseKeyPageState extends ConsumerState<LicenseKeyPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();

    // автозаполнение, если ключ уже сохранён
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final saved = ref.read(licenseKeyProvider);
      if (saved != null && saved.isNotEmpty) {
        _controller.text = saved;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(provisionPosControllerProvider);

    ref.listen(provisionPosControllerProvider, (prev, next) {
      next.whenOrNull(
        data: (res) {
          if (res == null) return;
          if (!context.mounted) return;
          context.goNamed(AppRouter.userName);
        },
        error: (e, _) {
          final msg = (e is ApiError) ? e.message : e.toString();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
        },
      );
    });

    final isLoading = async.isLoading;

    return Scaffold(
      backgroundColor: ThemeColors.grey10,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(40.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.vpn_key_rounded,
                  size: 64,
                  color: ThemeColors.darkGrey,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Активация кассы',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1C1E),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Введите лицензионный ключ для начала работы',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 40),

                TextField(
                  controller: _controller,
                  enabled: !isLoading,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: ThemeColors.darkGrey,
                  ),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'XXXX-XXXX-XXXX',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade300,
                      letterSpacing: 2,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: ThemeColors.darkGrey,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  inputFormatters: [LengthLimitingTextInputFormatter(16)],
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed:
                        isLoading
                            ? null
                            : () => ref
                                .read(provisionPosControllerProvider.notifier)
                                .run(_controller.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeColors.darkGrey,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child:
                        isLoading
                            ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Text(
                              'Активировать',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Вспомогательный класс для автоматического перевода в верхний регистр
