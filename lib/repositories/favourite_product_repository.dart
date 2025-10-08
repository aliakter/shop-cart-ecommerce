import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/favourite_product_response.dart';

class FavouriteProductRepository {
  final FavouriteProductApi api;

  FavouriteProductRepository({required this.api});

  Future<FavouriteProductResponse> getFavouriteProducts({int page = 1, int limit = 10}) {
    return api.getFavouriteProducts(page: page, limit: limit);
  }

  Future<bool> toggleFavorite(String productId) {
    return api.toggleFavorite(productId);
  }
}

class FavouriteProductApi {
  String? _authToken;
  FavouriteProductApi();

  Future<FavouriteProductResponse> getFavouriteProducts({int page = 1, int limit = 10}) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/my/favorites');
    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
      // add auth if needed
      'Authorization': 'Bearer $token'
    });

    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      return FavouriteProductResponse.fromJson(body);
    } else {
      throw Exception('Failed to load favourite products: ${resp.body}');
    }
  }

  Future<bool> toggleFavorite(String productId) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/products/$productId/fav/toggle');

    final resp = await http.post(uri, headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    });

    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      return body['data']['isFav'] ?? false;
    } else {
      throw Exception('Failed to toggle favorite: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }
}
