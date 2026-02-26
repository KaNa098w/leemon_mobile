import 'package:dio/dio.dart';
import 'package:leemon_mobile/core/models/pos_response.dart';

class PosTerminalService {
  final Dio _dio;

  PosTerminalService(this._dio);

  Future<PosTerminalResponse> getPosTerminal() async {
    final response = await _dio.get('/organizations/pos');

    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'Invalid POS response format: expected Map, got ${data.runtimeType}',
      );
    }

    return PosTerminalResponse.fromJson(data);
  }
}
