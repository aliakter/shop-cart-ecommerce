import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/category_product_response.dart';

class CategoryProductsRepository {
  final CategoryProductsApi api;

  CategoryProductsRepository({required this.api});

  Future<CategoryProductResponse> getCategoryProducts({int page = 1, int limit = 10, required String categoryId, String? userId}) {
    return api.fetchCategoryProducts(page: page, limit: limit, categoryId: categoryId, userId: userId!);
  }

  Future<bool> toggleFavorite(String productId) {
    return api.toggleFavorite(productId);
  }
}

class CategoryProductsApi {
  String? _authToken;
  CategoryProductsApi();

  Future<CategoryProductResponse> fetchCategoryProducts({
    int page = 1,
    int limit = 10,
    required String categoryId,
    String? userId,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      'categoryId': categoryId,
    };

    if (userId != null && userId.isNotEmpty) {
      queryParams['userId'] = userId; // add only if not null
    }
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/products').replace(queryParameters: queryParams);
    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
      // add auth if needed
      // 'Authorization': 'Bearer <token>'
    });

    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      return CategoryProductResponse.fromJson(body);
    } else {
      throw Exception('Failed to load category products: ${resp.statusCode} ${resp.body}');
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
