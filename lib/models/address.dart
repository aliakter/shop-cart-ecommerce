class Address {
  final String id;
   String? contactName;
   String? addressLine1;
   String? addressLine2;
   String? city;
   String? state;
   String? pinCode;
   String? address;
   String? contactPhone;
   bool isDefault;

  Address({
    required this.id,
     this.contactName,
     this.addressLine1,
    this.addressLine2,
     this.city,
     this.state,
     this.pinCode,
     this.address,
     this.contactPhone,
    this.isDefault = false,
  });

  Address copyWith({
    String? id,
    String? contactName,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? state,
    String? pinCode,
     String? address,
    String? contactPhone,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      contactName: contactName ?? this.contactName,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      address: address ?? this.address,
      contactPhone: contactPhone ?? this.contactPhone,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      contactName: json['contact_name'] as String,
      addressLine1: json['address_line1'] as String,
      addressLine2: json['address_line2'] as String?,
      city: json['city'] as String,
      state: json['state'] as String,
      pinCode: json['pin_code'] as String,
      address: json['address'] as String?,
      contactPhone: json['contact_phone'] as String,
      isDefault: json['is_default'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contact_name': contactName,
      'address_line1': addressLine1,
      'address_line2': addressLine2,
      'city': city,
      'state': state,
      'pin_code': pinCode,
      'address': address,
      'contact_phone': contactPhone,
      'is_default': isDefault,
    };
  }
}