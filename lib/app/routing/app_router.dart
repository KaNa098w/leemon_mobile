import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leemon_mobile/features/home/presentation/pages/product_search_page.dart';

import 'package:leemon_mobile/features/scanner/presentation/pages/barcode_scanner_screen.dart';
import 'package:leemon_mobile/features/home/presentation/pages/home_page.dart';
import 'package:leemon_mobile/features/auth/presentation/pages/cashier_login_page.dart';
import 'package:leemon_mobile/features/auth/presentation/pages/key_input_page.dart';
import 'package:leemon_mobile/features/auth/presentation/pages/post_pin_loading_page.dart';
import 'package:leemon_mobile/features/shell/presentation/widgets/main_controller.dart';
import 'package:leemon_mobile/core/providers/storage/cashier_provider.dart';
import 'package:leemon_mobile/core/providers/storage/key_provider.dart';

class AppRouter {
  AppRouter._();

  static const String home = '/';
  static const String key = '/key';
  static const String main = '/main';
  static const String user = '/user';
  static const String postPinLoading = '/post-pin-loading';
  static const String barcode = '/barcode';
  static const String search = '/search';

  static const String homeName = 'home';
  static const String keyName = 'key';
  static const String mainName = 'main';
  static const String userName = 'user';
  static const String postPinLoadingName = 'postPinLoading';
  static const String barcodeName = 'barcode';
  static const String searchName = 'search';
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final licenseKey = ref.watch(licenseKeyProvider);
  final cashier = ref.watch(cashierProvider);
  final hasKey = (licenseKey?.trim().isNotEmpty ?? false);
  final hasCashier = cashier != null;
  final isActivated = hasKey && hasCashier;

  return GoRouter(
    initialLocation: AppRouter.key,
    routes: <RouteBase>[
      GoRoute(
        path: AppRouter.home,
        name: AppRouter.homeName,
        builder: (context, state) => const HomePlaceholderPage(),
      ),
      GoRoute(
        path: AppRouter.key,
        name: AppRouter.keyName,
        builder: (context, state) => const LicenseKeyPage(),
      ),
      GoRoute(
        path: AppRouter.main,
        name: AppRouter.mainName,
        builder: (context, state) => const MainControllerNavigator(),
      ),
      GoRoute(
        path: AppRouter.user,
        name: AppRouter.userName,
        builder: (context, state) => const CashierLoginPage(),
      ),
      GoRoute(
        path: AppRouter.postPinLoading,
        name: AppRouter.postPinLoadingName,
        builder: (context, state) => const PostPinLoadingPage(),
      ),
      GoRoute(
        path: AppRouter.barcode,
        name: AppRouter.barcodeName,
        builder: (context, state) => const BarcodeScannerPage(),
      ),
      GoRoute(
        path: AppRouter.search,
        name: AppRouter.searchName,
        builder: (context, state) => const ProductSearchPage(),
      ),
    ],
    redirect: (context, state) {
      final loc = state.matchedLocation;

      final isKeyRoute = loc == AppRouter.key;
      final isUserRoute = loc == AppRouter.user;

      // нет полной активации -> нельзя на /user
      if (!isActivated && isUserRoute) return AppRouter.key;

      // полная активация есть -> на /key делать нечего
      if (isActivated && isKeyRoute) return AppRouter.user;

      return null;
    },
    errorBuilder:
        (context, state) =>
            Scaffold(body: Center(child: Text('Route error: ${state.error}'))),
  );
});
