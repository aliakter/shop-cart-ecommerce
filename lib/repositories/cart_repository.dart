import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/cart_get_response.dart';

class CartRepository {
  final CartApi api;

  CartRepository({required this.api});

  Future<bool> addToCart(String productId, int quantity, String selectedVariationId) {
    return api.addToCart(productId, quantity, selectedVariationId);
  }

  Future<List<CartItemData>> fetchCartItems() {
    return api.fetchCartItems();
  }
}

class CartApi {
  String? _authToken;

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }

  Future<bool> addToCart(String productId, int quantity, String selectedVariationId) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');

    final uri = Uri.parse('${Constant.baseUrl}/api/customer/cart');

    final body = json.encode({
      "productId": productId,
      "quantity": quantity,
      "selectedVariationId": selectedVariationId,
    });

    final resp = await http.post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: body,
    );

    print("33333333333333333: : ${resp.statusCode}");
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      final Map<String, dynamic> data = json.decode(resp.body);
      return data['success'] ?? false;
    } else {
      throw Exception('Failed to add to cart: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<List<CartItemData>> fetchCartItems() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/cart');
    final resp = await http.get(uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (resp.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(resp.body);
      if (data['success'] == true && data['data'] != null) {
        final List<dynamic> items = data['data'];
        return items.map((item) => CartItemData.fromJson(item)).toList();
      } else {
        return [];
      }
    } else {
      throw Exception('Failed to fetch cart: ${resp.statusCode}');
    }
  }
}
