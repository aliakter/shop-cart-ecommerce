class ChooseAddressGetResponse {
  final bool success;
  final String message;
  final List<Address> data;
  final int? count;

  ChooseAddressGetResponse({
    required this.success,
    required this.message,
    required this.data,
    this.count,
  });

  factory ChooseAddressGetResponse.fromJson(Map<String, dynamic> json) {
    return ChooseAddressGetResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Address.fromJson(e))
          .toList() ??
          [],
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data.map((e) => e.toJson()).toList(),
    'count': count,
  };
}

class Address {
  final String id;
  final String firstName;
  final String lastName;
  final String pinCode;
  final String city;
  final String state;
  final String address;
  final String phone;
  final String? email;
  final String userId;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  Address({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.pinCode,
    required this.city,
    required this.state,
    required this.address,
    required this.phone,
    this.email,
    required this.userId,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      pinCode: json['pinCode'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      userId: json['userId'] ?? '',
      isDefault: json['isDefault'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'pinCode': pinCode,
    'city': city,
    'state': state,
    'address': address,
    'phone': phone,
    'email': email,
    'userId': userId,
    'isDefault': isDefault,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
