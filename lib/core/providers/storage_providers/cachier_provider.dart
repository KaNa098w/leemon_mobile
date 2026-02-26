import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/core/providers/storage_providers/key_provider.dart';
import 'package:leemon_mobile/core/models/cachier_profile_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

final cashierProvider = StateNotifierProvider<CashierNotifier, CashierProfile?>(
  (ref) {
    final prefs = ref.watch(sharedPreferencesProvider);
    return CashierNotifier(prefs);
  },
);

class CashierNotifier extends StateNotifier<CashierProfile?> {
  CashierNotifier(this._prefs) : super(null) {
    _load();
  }

  final SharedPreferences _prefs;
  static const _key = 'cashier_profile';

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        state = CashierProfile.fromJson(map);
      }
    } catch (_) {
      // если сломалось — просто очистим
      _prefs.remove(_key);
      state = null;
    }
  }

  Future<void> setCashier(CashierProfile profile) async {
    state = profile;
    await _prefs.setString(_key, jsonEncode(profile.toJson()));
  }

  Future<void> clear() async {
    await _prefs.remove(_key);
    state = null;
  }
}
