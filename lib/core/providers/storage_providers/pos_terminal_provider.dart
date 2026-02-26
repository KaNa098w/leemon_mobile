import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/core/models/pos_response.dart';
import 'package:leemon_mobile/core/providers/storage_providers/key_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kPosTerminalPrefsKey = 'pos_terminal';

final posTerminalProvider =
    StateNotifierProvider<PosTerminalNotifier, PosTerminalModel?>((ref) {
      final prefs = ref.watch(sharedPreferencesProvider);
      return PosTerminalNotifier(prefs);
    });

class PosTerminalNotifier extends StateNotifier<PosTerminalModel?> {
  final SharedPreferences _prefs;

  PosTerminalNotifier(this._prefs) : super(null) {
    _load();
  }

  void _load() {
    final raw = _prefs.getString(_kPosTerminalPrefsKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        state = PosTerminalModel.fromJson(map);
      }
    } catch (_) {
      // если мусор - просто игнорим
    }
  }

  Future<void> setTerminal(PosTerminalModel terminal) async {
    state = terminal;
    await _prefs.setString(
      _kPosTerminalPrefsKey,
      jsonEncode(terminal.toJson()),
    );
  }

  Future<void> clear() async {
    state = null;
    await _prefs.remove(_kPosTerminalPrefsKey);
  }
}
