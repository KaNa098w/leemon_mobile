// ignore_for_file: public_member_api_docs

class PosTerminalResponse {
  final PosTerminalModel data;

  const PosTerminalResponse({required this.data});

  factory PosTerminalResponse.fromJson(Map<String, dynamic> json) {
    final inner = json['data'];
    if (inner is! Map<String, dynamic>) {
      throw Exception('Invalid POS response: "data" must be a Map');
    }
    return PosTerminalResponse(data: PosTerminalModel.fromJson(inner));
  }

  Map<String, dynamic> toJson() => {'data': data.toJson()};
}

class PosTerminalModel {
  final String id;
  final String key;
  final String name;

  final String accountId;
  final String storeId;
  final String organizationId;
  final String createdById;

  final String? deletedById;

  final PosTerminalTimestamp created;
  final PosTerminalTimestamp updated;

  const PosTerminalModel({
    required this.id,
    required this.key,
    required this.name,
    required this.accountId,
    required this.storeId,
    required this.organizationId,
    required this.createdById,
    required this.created,
    required this.updated,
    this.deletedById,
  });

  factory PosTerminalModel.fromJson(Map<String, dynamic> json) {
    return PosTerminalModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      key: (json['key'] ?? '').toString(),

      accountId: (json['account_id'] ?? '').toString(),
      storeId: (json['store_id'] ?? '').toString(),
      organizationId: (json['organization_id'] ?? '').toString(),
      createdById: (json['created_by_id'] ?? '').toString(),

      deletedById: json['deleted_by_id']?.toString(),

      created: PosTerminalTimestamp.fromJson(_mapOrThrow(json['created'], 'created')),
      updated: PosTerminalTimestamp.fromJson(_mapOrThrow(json['updated'], 'updated')),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'key': key,
        'account_id': accountId,
        'store_id': storeId,
        'organization_id': organizationId,
        'created_by_id': createdById,
        'deleted_by_id': deletedById,
        'created': created.toJson(),
        'updated': updated.toJson(),
      };
}

class PosTerminalTimestamp {
  final String human;  // "2 недели назад"
  final String string; // "2026-01-23T17:25:01+05:00"

  const PosTerminalTimestamp({
    required this.human,
    required this.string,
  });

  factory PosTerminalTimestamp.fromJson(Map<String, dynamic> json) {
    return PosTerminalTimestamp(
      human: (json['human'] ?? '').toString(),
      string: (json['string'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'human': human,
        'string': string,
      };

  /// Если удобно — можно получить DateTime (учтёт +05:00)
  DateTime? get parsed {
    try {
      return DateTime.parse(string);
    } catch (_) {
      return null;
    }
  }
}

Map<String, dynamic> _mapOrThrow(dynamic v, String field) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  throw Exception('Invalid POS response: "$field" must be a Map');
}
