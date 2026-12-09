import 'dart:convert';

import 'package:catalogo_produtos/repository/product_repository.dart';
import 'package:catalogo_produtos/service/product_service.dart';
import 'package:catalogo_produtos/view/pages/product_form_page.dart';
import 'package:catalogo_produtos/viewmodel/product_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'valida e cadastra produto com campos apresentados em português',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      var postRequests = 0;
      final service = ProductService(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            return http.Response(
              jsonEncode({'products': [], 'total': 0, 'skip': 0, 'limit': 0}),
              200,
            );
          }
          if (request.method == 'POST') {
            postRequests++;
            final payload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(jsonEncode({'id': 195, ...payload}), 201);
          }
          return http.Response('{}', 200);
        }),
      );
      final productViewModel = ProductViewModel(ProductRepository(service));
      await productViewModel.loadProducts();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: productViewModel,
          child: const MaterialApp(home: ProductFormPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Novo produto'), findsOneWidget);
      expect(find.text('Categoria'), findsOneWidget);
      await tester.tap(find.text('Cadastrar produto'));
      await tester.pumpAndSettle();
      expect(find.text('Informe o título'), findsOneWidget);
      expect(postRequests, 0);

      await tester.enterText(find.byType(TextFormField).at(0), 'Produto local');
      await tester.enterText(find.byType(TextFormField).at(1), '12,50');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Descrição de produto com tamanho suficiente.',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      expect(find.text('Beleza'), findsOneWidget);
      await tester.tap(find.text('Beleza'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cadastrar produto'));
      await tester.pumpAndSettle();

      expect(postRequests, 1);
      expect(productViewModel.products, hasLength(1));
      expect(productViewModel.products.single.id, 195);
      expect(productViewModel.products.single.category, 'beauty');
    },
  );
}
