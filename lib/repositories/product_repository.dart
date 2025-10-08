import 'package:http/http.dart' as http;
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/product.dart';
import 'dart:convert';

class ProductRepository {

  ProductRepository();

  Future<void> addProduct(Product product) async {
    final response = await http.post(
      Uri.parse('${Constant.baseUrl}/api/products'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to add product');
    }
  }

  Future<void> updateProduct(Product product) async {
    final response = await http.put(
      Uri.parse('${Constant.baseUrl}/api/products/${product.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update product');
    }
  }

  Future<void> deleteProduct(String productId) async {
    final response = await http.delete(
      Uri.parse('${Constant.baseUrl}/api/products/$productId'),
    );
    if (response.statusCode != 204) {
      throw Exception('Failed to delete product');
    }
  }
}