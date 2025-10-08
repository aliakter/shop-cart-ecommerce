import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/single_category_response.dart';
import '../models/category_product_response.dart';

class SingleCategoryRepository {
  final SingleCategoryApi? api;

  SingleCategoryRepository({required this.api});

  Future<SingleCategoryResponse> getSingleCategory({required String singleCatId}) {
    return api!.fetchSingleCategory(singleCatId: singleCatId);
  }

  Future<CategoryProductResponse> getSimilarCategoryProducts({int page = 1, int limit = 10, required String categoryId, required String vendorId, String? userId}) {
    return api!.fetchSimilarCategoryProducts(page: page, limit: limit, categoryId: categoryId, vendorId: vendorId, userId: userId!);
  }

  Future<bool> toggleFavorite(String productId) {
    return api!.toggleFavorite(productId);
  }
}

class SingleCategoryApi {
  String? _authToken;
  SingleCategoryApi();

  Future<SingleCategoryResponse> fetchSingleCategory({required String singleCatId}) async {
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/products/$singleCatId');
    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
      // add authorization if necessary:
      // 'Authorization': 'Bearer <token>',
    });

    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      return SingleCategoryResponse.fromJson(body);
    } else {
      throw Exception('Failed to load single categories: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<CategoryProductResponse> fetchSimilarCategoryProducts({
    int page = 1,
    int limit = 10,
    required String categoryId,
    required String vendorId,
    String? userId,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      'categoryId': categoryId,
      'vendorId': vendorId,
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

    print(resp.statusCode);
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
