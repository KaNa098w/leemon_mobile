import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:leemon_mobile/features/home/presentation/pages/home_page.dart';
import 'package:leemon_mobile/features/history/presentation/pages/sales_history_page.dart';
import 'package:leemon_mobile/app/routing/app_router.dart';
import 'package:leemon_mobile/core/providers/services/product_provider.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class NavItemData {
  final String title;
  final String activeSvg;
  final String inactiveSvg;

  const NavItemData({
    required this.title,
    required this.activeSvg,
    required this.inactiveSvg,
  });
}

class MainControllerNavigator extends StatefulWidget {
  final int initialIndex;

  const MainControllerNavigator({super.key, this.initialIndex = 0});

  @override
  State<MainControllerNavigator> createState() =>
      _MainControllerNavigatorState();
}

class _MainControllerNavigatorState extends State<MainControllerNavigator> {
  late final PersistentTabController _controller;

  static const double _iconSize = 26;

  final _navItems = const <NavItemData>[
    NavItemData(
      title: 'Главная',
      activeSvg: 'assets/svg/home_nav_active.svg',
      inactiveSvg: 'assets/svg/shop_nav.svg',
    ),
    NavItemData(
      title: 'Меню',
      activeSvg: 'assets/svg/catalog_active_nav.svg',
      inactiveSvg: 'assets/svg/catalog_nav.svg',
    ),
    NavItemData(
      title: 'Товары',
      activeSvg: 'assets/svg/fav_active_nav.svg',
      inactiveSvg: 'assets/svg/fav_nav.svg',
    ),
    NavItemData(
      title: 'Заказы',
      activeSvg: 'assets/svg/bag_active_nav.svg',
      inactiveSvg: 'assets/svg/bag_nav.svg',
    ),
    NavItemData(
      title: 'История',
      activeSvg: 'assets/svg/order_active_nav.svg',
      inactiveSvg: 'assets/svg/order_nav.svg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _controller.index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_controller.index != 0) {
          setState(() {});
          _controller.jumpToTab(0);
        }
      },
      child: PersistentTabView.custom(
        context,
        controller: _controller,
        screens: _buildScreens(),
        itemCount: _navItems.length,
        customWidget: _buildCustomNavBar(), // ✅ ВАЖНО: тут именно Widget
        confineToSafeArea: true,
        backgroundColor: ThemeColors.darkGrey,
        handleAndroidBackButtonPress: false,
        resizeToAvoidBottomInset: false,
        stateManagement: true,
        navBarHeight: 65,
        animationSettings: const NavBarAnimationSettings(
          navBarItemAnimation: ItemAnimationSettings(
            duration: Duration.zero,
            curve: Curves.linear,
          ),
          screenTransitionAnimation: ScreenTransitionAnimationSettings(
            animateTabTransition: false,
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }

  List<CustomNavBarScreen> _buildScreens() {
    return const [
      CustomNavBarScreen(
        screen: HomePlaceholderPage(),
      ), // ✅ вместо PlaceholderPage
      CustomNavBarScreen(screen: MenuPage()),
      CustomNavBarScreen(screen: PlaceholderPage(title: 'Товары')),
      CustomNavBarScreen(screen: PlaceholderPage(title: 'Корзина')),
      CustomNavBarScreen(screen: SalesHistoryPage()),
    ];
  }

  Widget _buildCustomNavBar() {
    return Container(
      color: ThemeColors.darkGrey,
      padding: const EdgeInsets.only(top: 5, bottom: 5, left: 5, right: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_navItems.length, (i) {
          final item = _navItems[i];
          final selected = _controller.index == i;

          return GestureDetector(
            onTap: () {
              // ✅ так надежнее, чем _controller.index = i
              setState(() {});
              _controller.jumpToTab(i);
            },
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  selected ? item.activeSvg : item.inactiveSvg,
                  width: _iconSize,
                  height: _iconSize,
                  // ✅ чтобы не было "пусто", если svg не найден/не подхватился
                  placeholderBuilder:
                      (_) => SizedBox(
                        width: _iconSize,
                        height: _iconSize,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 1.2),
                        ),
                      ),
                ),
                const SizedBox(height: 1),
                Text(
                  item.title,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: selected ? ThemeColors.orange : Colors.white,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class MenuPage extends ConsumerStatefulWidget {
  const MenuPage({super.key});

  @override
  ConsumerState<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<MenuPage> {
  bool _isSyncing = false;
  bool _isClearingProducts = false;
  double _syncProgress = 0;
  String _syncLabel = '';

  Future<void> _syncProducts() async {
    if (_isSyncing) return;
    setState(() {
      _isSyncing = true;
      _syncProgress = 0;
      _syncLabel = 'Подготовка синхронизации...';
    });

    try {
      final productService = ref.read(productServiceProvider);
      final count = await productService.syncProductsToHive(
        perPage: 200,
        onProgress: (p) {
          if (!mounted) return;
          setState(() {
            _syncProgress = p.pageProgress;
            _syncLabel =
                'Страница ${p.currentPage}/${p.lastPage} • ${p.loadedItems}/${p.totalItems}';
          });
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Синхронизация завершена: $count товаров')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка синхронизации товаров')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _syncProgress = 0;
          _syncLabel = '';
        });
      }
    }
  }

  Future<void> _clearProducts() async {
    if (_isSyncing || _isClearingProducts) return;

    final shouldClear = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Очистить товары?'),
            content: const Text('Все товары в локальном кэше будут удалены.'),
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
          ),
    );

    if (shouldClear != true) return;

    setState(() => _isClearingProducts = true);
    try {
      if (!Hive.isBoxOpen('products_box')) {
        await Hive.openBox('products_box');
      }
      final box = Hive.box('products_box');
      final count = box.length;
      await box.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Удалено товаров: $count')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Не удалось очистить товары')));
    } finally {
      if (mounted) {
        setState(() => _isClearingProducts = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColors.grey2,
      body: Center(
        child: SizedBox(
          width: 260,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSyncing ? null : _syncProducts,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeColors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child:
                      _isSyncing
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Text(
                            'Синхронизация',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                ),
              ),
              if (_isSyncing) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    _syncLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: LinearProgressIndicator(
                    value: _syncProgress > 0 ? _syncProgress : null,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(999),
                    backgroundColor: const Color(0xFFE5E7EB),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      ThemeColors.orange,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: (_isSyncing || _isClearingProducts)
                      ? null
                      : _clearProducts,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: ThemeColors.darkGrey),
                    foregroundColor: ThemeColors.darkGrey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isClearingProducts
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Очистить товары',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => context.goNamed(AppRouter.userName),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeColors.darkGrey,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Выход',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColors.grey2,
      body: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
