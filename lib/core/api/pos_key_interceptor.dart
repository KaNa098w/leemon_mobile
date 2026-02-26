import 'package:dio/dio.dart';

typedef PosKeyReader = String? Function();

class PosKeyInterceptor extends Interceptor {
  PosKeyInterceptor(this._getKey);

  final PosKeyReader _getKey;

  static const _prefix = '/organizations/pos';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final key = _getKey()?.trim();

    if (key != null && key.isNotEmpty) {
      final path = options.path;

      // Если путь начинается с /organizations/pos/ и ключ ещё не вставлен
      if (path.startsWith(_prefix) && !path.startsWith('$_prefix/$key')) {
        // Пример:
        // /organizations/pos/products -> /organizations/pos/<key>/products
        // /organizations/pos/something -> /organizations/pos/<key>/something
        final rest = path.substring(_prefix.length); // например "/products"
        options.path = '$_prefix/$key$rest';
      }
    }

    handler.next(options);
  }
}
