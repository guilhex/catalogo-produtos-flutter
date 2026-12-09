import 'dart:convert';

import 'package:catalogo_produtos/model/product.dart';
import 'package:catalogo_produtos/service/product_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const product = Product(
    id: 194,
    title: 'Produto de teste',
    description: 'Descrição válida do produto.',
    price: 25.5,
    category: 'beauty',
  );

  test('consulta todos os produtos e converte a resposta JSON', () async {
    final service = ProductService(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/products');
        expect(request.url.queryParameters['limit'], '0');
        return http.Response(
          jsonEncode({
            'products': [
              {
                'id': 1,
                'title': 'Produto da API',
                'description': 'Descrição de teste.',
                'price': 10,
                'category': 'beauty',
                'thumbnail': 'https://example.com/product.png',
              },
            ],
            'total': 194,
            'skip': 0,
            'limit': 0,
          }),
          200,
        );
      }),
    );

    final products = await service.fetchProducts();

    expect(products, hasLength(1));
    expect(products.single.id, 1);
    expect(products.single.title, 'Produto da API');
    expect(products.single.thumbnail, 'https://example.com/product.png');
  });

  test('cadastro usa o ID devolvido pela API', () async {
    final service = ProductService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/products/add');
        expect(request.headers['Content-Type'], 'application/json');
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['title'], product.title);
        expect(payload.containsKey('id'), isFalse);
        return http.Response(jsonEncode({...product.toJson(), 'id': 195}), 201);
      }),
    );

    final created = await service.createProduct(product);

    expect(created.id, 195);
    expect(created.title, product.title);
  });

  test('edição e exclusão enviam os métodos e caminhos esperados', () async {
    final requests = <http.Request>[];
    final service = ProductService(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }),
    );

    await service.updateProduct(product);
    await service.deleteProduct(product.id);

    expect(requests.map((request) => request.method), ['PUT', 'DELETE']);
    expect(requests.map((request) => request.url.path), [
      '/products/194',
      '/products/194',
    ]);
  });
}
