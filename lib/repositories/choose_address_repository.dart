import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/choose_address_get_response.dart';
import 'package:shop_cart/models/choose_address_request.dart';

class ChooseAddressRepository {
  final ChooseAddressApi? api;

  ChooseAddressRepository({required this.api});

  Future<ChooseAddressRequest?> postChooseAddress(ChooseAddressRequest request) {
    return api!.postActiveChooseAddress(request);
  }

  Future<ChooseAddressRequest?> updateChooseAddress(ChooseAddressRequest request, String updateAddressId) {
    return api!.updateActiveChooseAddress(request, updateAddressId);
  }

  Future<ChooseAddressGetResponse> getChooseAddress() {
    return api!.getActiveChooseAddress();
  }

  Future<void> deleteChooseAddress(String addressId) {
    return api!.deleteActiveChooseAddress(addressId);
  }

}

class ChooseAddressApi {
  String? _authToken;

  Future<ChooseAddressRequest> postActiveChooseAddress(ChooseAddressRequest request) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');

    final uri = Uri.parse('${Constant.baseUrl}/api/customer/addresses');

    final resp = await http.Client().post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(request.toJson()),
    );

    print("Request Body: ${jsonEncode(request.toJson())}");
    print("Auth Token: $token");
    print("Response: ${resp.statusCode} ${resp.body}");

    if (resp.statusCode == 200 || resp.statusCode == 201) {
      final Map<String, dynamic> jsonResp = json.decode(resp.body);

      if (jsonResp['success'] == true) {
        final data = jsonResp['data'];
        return ChooseAddressRequest(
          firstName: data['firstName'] ?? "",
          lastName: data['lastName'] ?? "",
          pinCode: data['pinCode'] ?? "",
          city: data['city'] ?? "",
          state: data['state'] ?? "",
          address: data['address'] ?? "",
          phone: data['phone'] ?? "",
          email: data['email'] ?? "",
        );
      } else {
        throw Exception('Failed to save address: ${jsonResp['message']}');
      }
    } else {
      throw Exception('Failed to save address: ${resp.statusCode} ${resp.body}');
    }
    // For analyzer safety, though code never reaches here
    return Future.error('Unexpected error: Could not save address');
  }

  Future<ChooseAddressRequest> updateActiveChooseAddress(ChooseAddressRequest request, String updateAddressId) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/addresses/$updateAddressId');

    final resp = await http.Client().put(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(request.toJson()),
    );

    print("Request Body: ${jsonEncode(request.toJson())}");
    print("Auth Token: $token");
    print("Response: ${resp.statusCode} ${resp.body}");

    if (resp.statusCode == 200) {
      final Map<String, dynamic> jsonResp = json.decode(resp.body);

      if (jsonResp['success'] == true) {
        final data = jsonResp['data'];
        return ChooseAddressRequest(
          firstName: data['firstName'] ?? "",
          lastName: data['lastName'] ?? "",
          pinCode: data['pinCode'] ?? "",
          city: data['city'] ?? "",
          state: data['state'] ?? "",
          address: data['address'] ?? "",
          phone: data['phone'] ?? "",
          email: data['email'] ?? "",
        );
      } else {
        throw Exception('Failed to update address: ${jsonResp['message']}');
      }
    } else {
      throw Exception('Failed to update address: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<ChooseAddressGetResponse> getActiveChooseAddress() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw 'You need to be logged in to access this feature';
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/addresses');

    final resp = await http.Client().get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (resp.statusCode == 200) {
      final Map<String, dynamic> jsonResp = json.decode(resp.body);
      return ChooseAddressGetResponse.fromJson(jsonResp);
    } else {
      final Map<String, dynamic> jsonResp = json.decode(resp.body);
      throw "${jsonResp['message']}";
    }
  }

  Future<void> deleteActiveChooseAddress(String addressId) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/addresses/$addressId');
    final resp = await http.Client().delete(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print("Delete Response: ${resp.statusCode} ${resp.body}");
    if (resp.statusCode == 200 || resp.statusCode == 204) {
      // success, do nothing
      return;
    } else {
      final Map<String, dynamic> jsonResp = json.decode(resp.body);
      throw Exception('Failed to delete address: ${jsonResp['message'] ?? resp.body}');
    }
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }
}
