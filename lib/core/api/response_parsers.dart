T parseMap<T>(
  Object? data,
  T Function(Map<String, dynamic>) fromJson, {
  String? debugName,
}) {
  if (data is Map<String, dynamic>) return fromJson(data);
  throw Exception(
    'Unexpected response type for $debugName: ${data.runtimeType}',
  );
}
