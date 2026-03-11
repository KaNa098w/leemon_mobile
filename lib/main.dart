import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:leemon_mobile/core/providers/storage/key_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leemon_mobile/core/api/app_config.dart';
import 'package:leemon_mobile/app/routing/app_router.dart';
import 'package:leemon_mobile/core/providers/storage/device_id_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru');
  final prefs = await SharedPreferences.getInstance();
  final savedEnv = prefs.getString('app_environment');
  final initialEnv =
      savedEnv == AppEnvironment.prod.name
          ? AppEnvironment.prod
          : AppEnvironment.dev;
  AppConfig.init(env: initialEnv);
  final deviceId = await _ensureDeviceId(prefs);
  await Hive.initFlutter();
  await Hive.openBox('products_box');

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        deviceIdProvider.overrideWithValue(deviceId),
      ],
      child: const App(),
    ),
  );
}

Future<String> _ensureDeviceId(SharedPreferences prefs) async {
  const key = 'device_id_storage';

  final existing = prefs.getString(key);
  if (existing != null && existing.trim().isNotEmpty) return existing.trim();

  final id = _generateDeviceId();
  await prefs.setString(key, id);
  return id;
}

String _generateDeviceId() {
  final r = Random.secure();
  final bytes = List<int>.generate(16, (_) => r.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
