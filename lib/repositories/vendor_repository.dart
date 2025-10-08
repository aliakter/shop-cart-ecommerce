import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/models/product.dart';
import 'package:shop_cart/models/vendor_profile.dart' hide Product;
import 'dart:convert';
import '../constants.dart';
import '../models/store_review_rating_response.dart';

class VendorProfileRepository {
  final VendorProfileApi api;

  VendorProfileRepository({required this.api});

  Future<List<Product>> getVendorProduct({required String vendorId}) {
    return api.getVendorProducts(vendorId: vendorId);
  }

  // Future<List<Review>> getVendorReview({required String vendorId}) {
  //   return api.getVendorReviews(vendorId: vendorId);
  // }

  Future<void> addProducts({required String vendorId, required Product product}) {
    return api.addProduct(vendorId: vendorId, product: product);
  }

  Future<VendorProfileResponse> fetchVendorProfile({required String storeId, String? userId}) {
    return api.getVendorProfile(storeId: storeId, userId: userId);
  }

  Future<bool> toggleFavorite(String productId) {
    return api.toggleFavorite(productId);
  }

  Future<Map<String, dynamic>> toggleFollow(String storeId) {
    return api.toggleFollow(storeId);
  }

  Future<StoreReviewRatingResponse> getReviewRating({required String storeId, required String starFilter, required String sortBy}) {
    return api.fetchReviewRating(storeId: storeId, starFilter: starFilter, sortBy: sortBy);
  }

  Future<Map<String, dynamic>> fetchVendorStatus() async {
    return api.fetchVendorStatus();
  }
}

class VendorProfileApi {
  String? _authToken;
  VendorProfileApi();

  Future<List<Product>> getVendorProducts({required String vendorId}) async {
    final response = await http.get(Uri.parse('${Constant.baseUrl}/api/vendors/$vendorId/products'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  // Future<List<Review>> getVendorReviews({required String vendorId}) async {
  //   final response = await http.get(Uri.parse('${Constant.baseUrl}/api/vendors/$vendorId/reviews'));
  //   if (response.statusCode == 200) {
  //     final data = jsonDecode(response.body)['data'] as List;
  //     return data.map((json) => Review.fromJson(json)).toList();
  //   } else {
  //     throw Exception('Failed to load reviews');
  //   }
  // }

  Future<void> addProduct({required String vendorId, required  Product product}) async {
    final response = await http.post(
      Uri.parse('${Constant.baseUrl}/api/vendors/$vendorId/products'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add product');
    }
  }

  Future<VendorProfileResponse> getVendorProfile({required String storeId, String? userId}) async {
    final queryParams = <String, String>{};
    if (userId != null && userId.isNotEmpty) {
      queryParams['userId'] = userId;
    }

    final uri = Uri.parse('${Constant.baseUrl}/api/customer/stores/$storeId').replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
    });
    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      return VendorProfileResponse.fromJson(body);
    } else {
      throw Exception('Failed to load single categories: ${resp.body}');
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

  Future<Map<String, dynamic>> toggleFollow(String storeId) async {
    final token = await getAuthToken();
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/stores/$storeId/follow');

    final resp = await http.post(uri, headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    });

    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      final data = body['data'] as Map<String, dynamic>?;
      return {
        'isFollowing': data?['isFollowing'] ?? false,
        'followersCount': data?['followersCount'] ?? 0,
      };
    } else {
      throw Exception('Failed to toggle follow: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<StoreReviewRatingResponse> fetchReviewRating({required String storeId, required String starFilter, required String sortBy}) async {
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/stores/$storeId/reviews?starFilter=$starFilter&sortBy=$sortBy');

    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
      // add authorization if necessary:
      // 'Authorization': 'Bearer <token>',
    });

    print(resp.body);
    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body) as Map<String, dynamic>;
      return StoreReviewRatingResponse.fromJson(body);
    } else {
      throw Exception('Failed to load store review rating: ${resp.body}');
    }
  }

  Future<Map<String, dynamic>> fetchVendorStatus() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/vendor-request/status');

    final resp = await http.get(uri, headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    });
    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      print("####################: : ${body}");
      return body;
    } else {
      throw Exception('Failed to user status: ${resp.statusCode} ${resp.body}');
    }
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }
}