import 'package:dio/dio.dart';
import 'api_error.dart';

ApiError mapDioError(Object error) {
  if (error is DioException) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    // Попробуем вытащить message/code из типичных JSON-ответов
    String? message;
    String? code;

    if (data is Map<String, dynamic>) {
      final m = data['message'];
      if (m is String && m.trim().isNotEmpty) message = m;

      final c = data['code'];
      if (c is String && c.trim().isNotEmpty) code = c;
    }

    message ??= switch (error.type) {
      DioExceptionType.connectionTimeout => 'Таймаут соединения',
      DioExceptionType.sendTimeout => 'Таймаут отправки данных',
      DioExceptionType.receiveTimeout => 'Таймаут получения данных',
      DioExceptionType.badCertificate => 'Проблема с сертификатом',
      DioExceptionType.cancel => 'Запрос отменён',
      DioExceptionType.connectionError => 'Нет соединения с сетью',
      DioExceptionType.badResponse => 'Ошибка ответа сервера',
      _ => 'Неизвестная ошибка сети',
    };

    return ApiError(
      message: message,
      statusCode: status,
      code: code,
      details: data ?? error.message,
    );
  }

  return ApiError(message: 'Неизвестная ошибка', details: error);
}
