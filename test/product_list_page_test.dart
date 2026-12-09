import 'dart:convert';

import 'package:catalogo_produtos/repository/favorites_repository.dart';
import 'package:catalogo_produtos/repository/product_repository.dart';
import 'package:catalogo_produtos/service/product_service.dart';
import 'package:catalogo_produtos/view/pages/product_list_page.dart';
import 'package:catalogo_produtos/viewmodel/favorites_viewmodel.dart';
import 'package:catalogo_produtos/viewmodel/product_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pede confirmação antes de excluir e permite cancelar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var deleteRequests = 0;
    final service = ProductService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'products': [
                {
                  'id': 1,
                  'title': 'Produto de teste',
                  'description': 'Descrição de produto para teste.',
                  'price': 10.5,
                  'category': 'beauty',
                  'thumbnail': '',
                },
              ],
              'total': 1,
              'skip': 0,
              'limit': 0,
            }),
            200,
          );
        }
        if (request.method == 'DELETE') {
          deleteRequests++;
          return http.Response('{}', 200);
        }
        return http.Response('{}', 200);
      }),
    );
    final productViewModel = ProductViewModel(ProductRepository(service));
    await productViewModel.loadProducts();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: productViewModel),
          ChangeNotifierProvider(
            create: (_) => FavoritesViewModel(FavoritesRepository()),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: ProductListPage())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mais opções').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir produto').first);
    await tester.pumpAndSettle();

    expect(find.text('Excluir este produto?'), findsOneWidget);
    expect(deleteRequests, 0);

    await tester.tap(find.text('Manter produto'));
    await tester.pumpAndSettle();
    expect(find.text('Produto de teste'), findsOneWidget);
    expect(deleteRequests, 0);

    await tester.tap(find.byTooltip('Mais opções').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir produto').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir produto').last);
    await tester.pumpAndSettle();

    expect(deleteRequests, 1);
    expect(find.textContaining('O catálogo está vazio.'), findsOneWidget);
  });
}
