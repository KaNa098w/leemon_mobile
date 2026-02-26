import 'package:dio/dio.dart';
import '../../../core/api/response_parsers.dart';
import '../../../core/models/pos_provision_response.dart';

class AuthService {
  AuthService(this._dio);

  final Dio _dio;

  Future<PosProvisionResponse> provisionPos({required String key}) async {
    final safeKey = key.trim();

    final res = await _dio.get(
      '/organizations/pos/$safeKey',
      queryParameters: {'include': 'users'},
    );

    return parseMap(
      res.data,
      PosProvisionResponse.fromJson,
      debugName: 'PosProvisionResponse',
    );
  }
}
