class BusinessTypeResponse {
  final bool success;
  final String message;
  final List<BusinessType> data;

  BusinessTypeResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory BusinessTypeResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['data']['data'] as List)
        .map((e) => BusinessType.fromJson(e))
        .toList();

    return BusinessTypeResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: list,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'data': data.map((e) => e.toJson()).toList(),
      },
    };
  }
}

class BusinessType {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  BusinessType({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusinessType.fromJson(Map<String, dynamic> json) {
    return BusinessType(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
