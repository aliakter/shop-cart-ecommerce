// Updated user.dart (no changes needed, but ensuring it's here for reference)
enum UserRole {
  guest,
  customer,
  vendorPending, // Waiting for admin approval
  vendor, // Approved vendor
  admin,
}

class User {
  final String id;
  final UserRole? role;
  final String? username;
  final String? deviceId;
  final String? phone;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? pinCode;
  final String? city;
  final String? state;
  final String? address;
  final String? storeName;
  final String? storePinCode;
  final String? storeCity;
  final String? storeState;
  final String? storeAddress;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? youtubeUrl;
  final String? profileImage;
  final String? storeCoverImage;
  final String? storeProfile;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String?
  status; // New field for status (e.g., pending, approved, live, rejected)

  User({
    required this.id,
    this.role,
    this.deviceId,
    this.username,
    this.phone,
    this.email,
    this.firstName,
    this.lastName,
    this.pinCode,
    this.city,
    this.state,
    this.storeName,
    this.storePinCode,
    this.storeCity,
    this.storeState,
    this.address,
    this.storeAddress,
    this.facebookUrl,
    this.instagramUrl,
    this.youtubeUrl,
    this.profileImage,
    this.storeCoverImage,
    this.storeProfile,
    this.createdAt,
    this.updatedAt,
    this.status, // Default to null if not provided
  });

  User copyWith({
    String? id,
    UserRole? role,
    String? deviceId,
    String? username,
    String? phone,
    String? email,
    String? firstName,
    String? lastName,
    String? pinCode,
    String? city,
    String? state,
    String? storeName,
    String? storePinCode,
    String? storeCity,
    String? storeState,
    String? address,
    String? storeAddress,
    String? facebookUrl,
    String? instagramUrl,
    String? youtubeUrl,
    String? profileImage,
    String? storeCoverImage,
    String? storeProfile,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? status,
  }) {
    return User(
      id: id ?? this.id,
      role: role ?? this.role,
      deviceId: deviceId ?? this.deviceId,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      pinCode: pinCode ?? this.pinCode,
      city: city ?? this.city,
      state: state ?? this.state,
      storeName: storeName ?? this.storeName,
      storePinCode: storePinCode ?? this.storePinCode,
      storeCity: storeCity ?? this.storeCity,
      storeState: storeState ?? this.storeState,
      address: address ?? this.address,
      storeAddress: storeAddress ?? this.storeAddress,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      profileImage: profileImage ?? "",
      storeCoverImage: storeCoverImage ?? this.storeCoverImage,
      storeProfile: storeProfile ?? this.storeProfile,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role.toString().split('.').last,
      'deviceId': deviceId,
      'username': username,
      'phone': phone,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'pinCode': pinCode,
      'city': city,
      'state': state,
      'storeName': storeName,
      'storePinCode': storePinCode,
      'storeCity': storeCity,
      'storeState': storeState,
      'address': address,
      'storeAddress': storeAddress,
      'facebookUrl': facebookUrl,
      'instagramUrl': instagramUrl,
      'youtubeUrl': youtubeUrl,
      'profileImage': profileImage,
      'storeCoverImage': storeCoverImage,
      'storeProfile': storeProfile,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'status': status,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${json['role']}',
        orElse: () => UserRole.customer,
      ),
      deviceId: json['deviceId'],
      username: json['username'],
      phone: json['phone'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      pinCode: json['pinCode'],
      city: json['city'],
      state: json['state'],
      storeName: json['storeName'],
      storePinCode: json['storePinCode'],
      storeCity: json['storeCity'],
      storeState: json['storeState'],
      address: json['address'],
      storeAddress: json['storeAddress'],
      facebookUrl: json['facebookUrl'],
      instagramUrl: json['instagramUrl'],
      youtubeUrl: json['youtubeUrl'],
      profileImage: json['profileImage'],
      storeCoverImage: json['storeCoverImage'],
      storeProfile: json['storeProfile'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      status: json['status'],
    );
  }

  String get fullAddress {
    return '$address, $city, $state , $pinCode';
  }
}
