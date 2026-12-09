import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/product.dart';
import '../utils/api_exception.dart';

/// Service: única classe que conhece a URL e o formato da API.
/// Não guarda estado; apenas faz as requisições HTTP.
class ProductService {
  ProductService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://dummyjson.com';
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  /// GET /products
  Future<List<Product>> fetchProducts() async {
    final response = await _client
        // DummyJSON retorna apenas 30 itens por padrão; limit=0 solicita todos.
        .get(Uri.parse('$_baseUrl/products?limit=0'))
        .timeout(_timeout);
    _ensureSuccess(response);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['products'] as List<dynamic>;
    return items
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST /products/add
  Future<Product> createProduct(Product product) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl/products/add'),
          headers: _jsonHeaders,
          body: jsonEncode(product.toCreateJson()),
        )
        .timeout(_timeout);
    _ensureSuccess(response);
    return Product.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// PUT /products/{id}
  Future<void> updateProduct(Product product) async {
    final response = await _client
        .put(
          Uri.parse('$_baseUrl/products/${product.id}'),
          headers: _jsonHeaders,
          body: jsonEncode(product.toJson()),
        )
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  /// DELETE /products/{id}
  Future<void> deleteProduct(int id) async {
    final response = await _client
        .delete(Uri.parse('$_baseUrl/products/$id'))
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    final code = response.statusCode;
    if (code >= 200 && code < 300) return;
    if (code == 404) {
      throw const ApiException('Produto não encontrado na API.');
    }
    throw ApiException('Erro ao acessar a API (código $code).');
  }
}
