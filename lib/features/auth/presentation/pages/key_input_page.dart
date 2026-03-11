import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leemon_mobile/features/auth/application/provision_pos_controller.dart';
import 'package:leemon_mobile/core/api/api_error.dart';
import 'package:leemon_mobile/core/api/app_config.dart';
import 'package:leemon_mobile/core/api/dio_providers.dart';
import 'package:leemon_mobile/app/routing/app_router.dart';
import 'package:leemon_mobile/core/providers/storage/key_provider.dart';
import 'package:leemon_mobile/core/providers/services/auth_provider.dart';
import 'package:leemon_mobile/core/providers/services/pos_providers.dart';
import 'package:leemon_mobile/core/providers/services/product_provider.dart';
import 'package:leemon_mobile/core/providers/services/history_provider.dart';
import 'package:leemon_mobile/core/providers/services/sales_provider.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';

class LicenseKeyPage extends ConsumerStatefulWidget {
  const LicenseKeyPage({super.key});

  @override
  ConsumerState<LicenseKeyPage> createState() => _LicenseKeyPageState();
}

class _LicenseKeyPageState extends ConsumerState<LicenseKeyPage> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;
  int _keyIconTapCount = 0;
  bool _isEnvDialogOpen = false;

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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(provisionPosControllerProvider);

    ref.listen(provisionPosControllerProvider, (prev, next) {
      next.whenOrNull(
        data: (res) {
          if (res == null) return;
          setState(() => _errorText = null);
          if (!context.mounted) return;
          context.goNamed(AppRouter.userName);
        },
        error: (e, _) {
          final msg = (e is ApiError) ? e.message : e.toString();
          setState(() => _errorText = msg);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(msg)));
        },
      );
    });

    final isLoading = async.isLoading;
    final currentEnv = AppConfig.I.environment;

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
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _onKeyIconTap,
                  child: const Icon(
                    Icons.vpn_key_rounded,
                    size: 64,
                    color: ThemeColors.darkGrey,
                  ),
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
                const SizedBox(height: 10),
                Text(
                  'Окружение: ${currentEnv == AppEnvironment.prod ? 'PROD' : 'DEV'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ThemeColors.darkGrey,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 40),

                TextField(
                  controller: _controller,
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() => _errorText = null);
                    }
                  },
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
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ],

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed:
                        isLoading
                            ? null
                            : () {
                              setState(() => _errorText = null);
                              ref
                                  .read(
                                    provisionPosControllerProvider.notifier,
                                  )
                                  .run(_controller.text);
                            },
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

  Future<void> _onKeyIconTap() async {
    if (_isEnvDialogOpen) return;

    final nextCount = _keyIconTapCount + 1;
    if (nextCount < 10) {
      setState(() => _keyIconTapCount = nextCount);
      return;
    }

    setState(() {
      _keyIconTapCount = 0;
      _isEnvDialogOpen = true;
    });

    final selectedEnv = await showDialog<AppEnvironment>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _EnvSelectDialog(current: AppConfig.I.environment),
    );

    if (mounted) {
      setState(() => _isEnvDialogOpen = false);
    }

    if (selectedEnv == null || selectedEnv == AppConfig.I.environment) return;

    await ref
        .read(sharedPreferencesProvider)
        .setString('app_environment', selectedEnv.name);
    AppConfig.init(env: selectedEnv);
    ref.invalidate(dioProvider);
    ref.invalidate(authServiceProvider);
    ref.invalidate(posTerminalServiceProvider);
    ref.invalidate(productServiceProvider);
    ref.invalidate(saleRemoteDataSourceProvider);
    ref.invalidate(refundsServiceProvider);
    ref.invalidate(salesServiceProvider);
    ref.invalidate(provisionPosControllerProvider);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Переключено на ${selectedEnv == AppEnvironment.prod ? 'PROD' : 'DEV'}',
        ),
      ),
    );
    setState(() {});
  }
}

class _EnvSelectDialog extends StatelessWidget {
  const _EnvSelectDialog({required this.current});

  final AppEnvironment current;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7F9FC), Colors.white],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Выберите окружение',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Скрытое меню разработчика',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            _EnvCard(
              title: 'DEV',
              subtitle: 'stage.leemon.kz',
              icon: Icons.code_rounded,
              active: current == AppEnvironment.dev,
              onTap: () => Navigator.of(context).pop(AppEnvironment.dev),
            ),
            const SizedBox(height: 10),
            _EnvCard(
              title: 'PROD',
              subtitle: 'leemon.kz',
              icon: Icons.public_rounded,
              active: current == AppEnvironment.prod,
              onTap: () => Navigator.of(context).pop(AppEnvironment.prod),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Закрыть'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnvCard extends StatelessWidget {
  const _EnvCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: active ? const Color(0xFFEEF4FF) : Colors.white,
            border: Border.all(
              color: active ? const Color(0xFF2A64FF) : const Color(0xFFE6E8EE),
              width: active ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: active ? const Color(0xFF2A64FF) : const Color(0xFFF1F3F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: active ? Colors.white : const Color(0xFF4A4E57),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1C1E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              if (active)
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF2A64FF),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
