import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leemon_mobile/core/api/dio_providers.dart';
import 'package:leemon_mobile/core/services/pos_service.dart';

final posTerminalServiceProvider = Provider<PosTerminalService>((ref) {
  final dio = ref.watch(dioProvider); // тот же dioProvider что и у остальных
  return PosTerminalService(dio);
});
