class ApiError implements Exception {
  ApiError({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final Object? details;

  @override
  String toString() => 'ApiError(statusCode=$statusCode, code=$code, message=$message)';
}
