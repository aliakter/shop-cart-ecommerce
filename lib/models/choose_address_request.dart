class ChooseAddressRequest {
  final String firstName;
  final String lastName;
  final String pinCode;
  final String city;
  final String state;
  final String address;
  final String phone;
  final String email;

  ChooseAddressRequest({
    required this.firstName,
    required this.lastName,
    required this.pinCode,
    required this.city,
    required this.state,
    required this.address,
    required this.phone,
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      "firstName": firstName,
      "lastName": lastName,
      "pinCode": pinCode,
      "city": city,
      "state": state,
      "address": address,
      "phone": phone,
      "email": email,
    };
  }
}
