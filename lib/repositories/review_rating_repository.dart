import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/review_rating_response.dart';
import 'package:shop_cart/models/review_request_model.dart';

class ReviewRatingRepository {
  final ReviewRatingApi? api;

  ReviewRatingRepository({required this.api});

  Future<ReviewRatingResponse> getReviewRating({required String productId, required String starFilter, required String sortBy}) {
    return api!.fetchReviewRating(productId: productId, starFilter: starFilter, sortBy: sortBy);
  }

  Future<bool> postReview({required ReviewRequestModel reviewData, required String productId}) {
    return api!.postReview(reviewData, productId);
  }
}

class ReviewRatingApi {
  String? _authToken;

  Future<ReviewRatingResponse> fetchReviewRating({required String productId, required String starFilter, required String sortBy}) async {
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/products/$productId/reviews?starFilter=$starFilter&sortBy=$sortBy');

    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
      // add authorization if necessary:
      // 'Authorization': 'Bearer <token>',
    });

    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body) as Map<String, dynamic>;
      return ReviewRatingResponse.fromJson(body);
    } else {
      throw Exception('Failed to load review rating: ${resp.body}');
    }
  }

  Future<bool> postReview(ReviewRequestModel reviewData, String productId) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');

    final uri = Uri.parse('${Constant.baseUrl}/api/customer/products/$productId/reviews'); // Your endpoint

    final resp = await http.Client().post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(reviewData.toJson()),
    );

    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return true;
    } else {
      throw Exception('Failed to post review');
    }
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }
}
