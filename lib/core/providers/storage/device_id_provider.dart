import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Значение обязано быть overridden в main()
final deviceIdProvider = Provider<String>((ref) {
  throw UnimplementedError('deviceIdProvider must be overridden in main()');
});
