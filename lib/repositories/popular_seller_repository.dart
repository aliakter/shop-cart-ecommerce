import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/popular_seller_response.dart';

class PopularSellerRepository {
  final PopularSellerApi? api;

  PopularSellerRepository({required this.api});

  Future<VerifiedStoresResponse> getPopularSeller() {
    return api!.fetchPopularSeller();
  }
}

class PopularSellerApi {
  PopularSellerApi();

  Future<VerifiedStoresResponse> fetchPopularSeller() async {
    final uri = Uri.parse('${Constant.baseUrl}/api/customer/stores');

    final resp = await http.Client().get(uri, headers: {
      'Accept': 'application/json',
      // add authorization if necessary:
      // 'Authorization': 'Bearer <token>',
    });
    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body) as Map<String, dynamic>;
      return VerifiedStoresResponse.fromJson(body);
    } else {
      throw Exception('Failed to load popular seller: ${resp.body}');
    }
  }
}
