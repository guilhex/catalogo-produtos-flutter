import 'dart:convert';

import 'package:catalogo_produtos/model/product.dart';
import 'package:catalogo_produtos/repository/product_repository.dart';
import 'package:catalogo_produtos/service/product_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'preserva cadastro, edição e exclusão ao recriar o repositório',
    () async {
      SharedPreferences.setMockInitialValues({});
      final service = ProductService(
        client: MockClient((request) async {
          if (request.method == 'GET') return http.Response(_catalogJson, 200);
          if (request.method == 'POST') {
            final payload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(jsonEncode({'id': 3, ...payload}), 201);
          }
          return http.Response('{}', 200);
        }),
      );
      final repository = ProductRepository(service);

      expect(await repository.fetchAll(), hasLength(2));
      final created = await repository.create(_product(999, 'Novo produto'));
      expect(created.id, 3);

      await repository.update(_product(1, 'Produto editado'));
      await repository.delete(2);

      final reloadedRepository = ProductRepository(service);
      final productsAfterRestart = await reloadedRepository.fetchAll();

      expect(productsAfterRestart.map((product) => product.id), [1, 3]);
      expect(productsAfterRestart.first.title, 'Produto editado');
      expect(productsAfterRestart.last.title, 'Novo produto');

      final offlineRepository = ProductRepository(
        ProductService(
          client: MockClient((_) async => http.Response('{}', 503)),
        ),
      );
      final cachedProducts = await offlineRepository.fetchAll();
      expect(cachedProducts.map((product) => product.id), [1, 3]);
    },
  );
}

const String _catalogJson = '''
{
  "products": [
    {"id": 1, "title": "Produto original", "description": "Descrição de teste", "price": 10, "category": "beauty"},
    {"id": 2, "title": "Outro produto", "description": "Descrição de teste", "price": 20, "category": "groceries"}
  ],
  "total": 2,
  "skip": 0,
  "limit": 0
}
''';

Product _product(int id, String title) => Product(
  id: id,
  title: title,
  description: 'Descrição de teste válida.',
  price: 12.5,
  category: 'beauty',
);
