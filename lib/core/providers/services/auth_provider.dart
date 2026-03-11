import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:leemon_mobile/core/api/dio_providers.dart';
import 'package:leemon_mobile/core/services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthService(dio);
});
