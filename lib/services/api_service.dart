import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const _baseUrl = 'https://fakestoreapi.com';

  Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse('$_baseUrl/products'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load products');
    }

    final List data = json.decode(response.body);
    return data.map((e) => Product.fromJson(e)).toList();
  }
}
