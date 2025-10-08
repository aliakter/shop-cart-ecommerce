import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shop_cart/constants.dart';
import '../models/category_response.dart';

class CategoryRepository {
  final CategoryApi? api;

  CategoryRepository({required this.api});

  Future<CategoryResponse> getActiveCategories({int page = 1, int limit = 10}) {
    return api!.fetchActiveCategories(page: page, limit: limit);
  }
}

class CategoryApi {
  CategoryApi();

  Future<CategoryResponse> fetchActiveCategories({int page = 1, int limit = 10}) async {
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/categories/active?page=$page&limit=$limit');

    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
      // add authorization if necessary:
      // 'Authorization': 'Bearer <token>',
    });
    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body) as Map<String, dynamic>;
      return CategoryResponse.fromJson(body);
    } else {
      throw Exception('Failed to load categories: ${resp.statusCode} ${resp.body}');
    }
  }
}
