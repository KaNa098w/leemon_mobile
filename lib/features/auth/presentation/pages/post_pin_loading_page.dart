import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:leemon_mobile/app/routing/app_router.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';
import 'package:leemon_mobile/core/models/pos_response.dart';
import 'package:leemon_mobile/core/providers/services/pos_providers.dart';
import 'package:leemon_mobile/core/providers/services/product_provider.dart';
import 'package:leemon_mobile/core/providers/storage/pos_terminal_provider.dart';

class PostPinLoadingPage extends ConsumerStatefulWidget {
  const PostPinLoadingPage({super.key});

  @override
  ConsumerState<PostPinLoadingPage> createState() => _PostPinLoadingPageState();
}

class _PostPinLoadingPageState extends ConsumerState<PostPinLoadingPage> {
  bool _isLoading = false;
  double _progress = 0;
  String _label = 'Подготовка...';
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _progress = 0;
      _label = 'Получаем данные кассы...';
    });

    try {
      try {
        final posService = ref.read(posTerminalServiceProvider);
        final posResp = await posService.getPosTerminal();
        final PosTerminalModel terminal = posResp.data;
        await ref.read(posTerminalProvider.notifier).setTerminal(terminal);
      } on DioException {
        // POS не блокирует вход.
      } catch (_) {
        // POS не блокирует вход.
      }

      final productService = ref.read(productServiceProvider);
      if (productService.hasCachedProducts()) {
        setState(() {
          _progress = 1;
          _label = 'Товары уже загружены';
        });
      } else {
        setState(() {
          _progress = 0;
          _label = 'Начинаем загрузку товаров...';
        });
        await productService.syncProductsToHive(
          perPage: 200,
          onProgress: (p) {
            if (!mounted) return;
            setState(() {
              _progress = p.pageProgress;
              _label =
                  'Загрузка товаров: ${p.loadedItems}/${p.totalItems} (страница ${p.currentPage}/${p.lastPage})';
            });
          },
        );
      }

      if (!mounted) return;
      context.goNamed(AppRouter.mainName);
    } on DioException {
      if (!mounted) return;
      setState(() => _error = 'Ошибка сети при загрузке товаров');
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Не удалось подготовить данные');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _error != null;
    final percent = (_progress * 100).clamp(0, 100).round();
    return Scaffold(
      backgroundColor: ThemeColors.grey10,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 560),
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Color(0xFFF8FAFF)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: hasError
                      ? const Color(0xFFFFECEC)
                      : const Color(0xFFEFF4FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasError ? Icons.error_outline_rounded : Icons.sync_rounded,
                  size: 36,
                  color: hasError ? const Color(0xFFD32F2F) : ThemeColors.darkGrey,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                hasError ? 'Ошибка загрузки' : 'Подготовка кассы',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1C1E),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasError ? _error! : _label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: hasError ? const Color(0xFFB3261E) : Colors.black54,
                ),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: hasError ? 0 : (_progress > 0 ? _progress : null),
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE8ECF3),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    ThemeColors.darkGrey,
                  ),
                ),
              ),
              if (!hasError) ...[
                const SizedBox(height: 8),
                Text(
                  '$percent%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ThemeColors.darkGrey,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              if (hasError) ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _run,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeColors.darkGrey,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Повторить',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => context.goNamed(AppRouter.userName),
                  child: const Text('Назад'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
