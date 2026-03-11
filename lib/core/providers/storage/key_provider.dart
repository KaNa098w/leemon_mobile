import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Провайдер для SharedPreferences (инициализируется при старте)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

// Основной провайдер состояния ключа
final licenseKeyProvider = StateNotifierProvider<LicenseKeyNotifier, String?>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LicenseKeyNotifier(prefs);
});

class LicenseKeyNotifier extends StateNotifier<String?> {
  LicenseKeyNotifier(this._prefs) : super(null) {
    _loadKey();
  }

  final SharedPreferences _prefs;
  static const _key = 'license_key_storage';

  void _loadKey() {
    final v = _prefs.getString(_key)?.trim();
    state = (v == null || v.isEmpty) ? null : v;
  }

  Future<void> saveKey(String newKey) async {
    final v = newKey.trim();
    if (v.isEmpty) {
      await clearKey();
      return;
    }
    await _prefs.setString(_key, v);
    state = v;
  }

  Future<void> clearKey() async {
    await _prefs.remove(_key);
    state = null;
  }

  bool get isActivated => (state?.isNotEmpty ?? false);
}
