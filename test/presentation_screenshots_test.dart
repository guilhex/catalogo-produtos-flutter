import 'dart:convert';
import 'dart:io';

import 'package:catalogo_produtos/main.dart';
import 'package:catalogo_produtos/model/product.dart';
import 'package:catalogo_produtos/repository/favorites_repository.dart';
import 'package:catalogo_produtos/repository/product_repository.dart';
import 'package:catalogo_produtos/service/product_service.dart';
import 'package:catalogo_produtos/viewmodel/favorites_viewmodel.dart';
import 'package:catalogo_produtos/viewmodel/product_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  setUpAll(() async {
    final fontLoader = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
    await fontLoader.load();

    final iconFontBytes = await File('test/fonts/MaterialIcons-Regular.otf')
        .readAsBytes();
    final iconFontLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(iconFontBytes)));
    await iconFontLoader.load();
  });

  testWidgets('captura o catálogo com filtros e cartões', (tester) async {
    await _pumpCatalog(tester);
    await expectLater(
      find.byType(CatalogoApp),
      matchesGoldenFile('goldens/catalogo.png'),
    );
  });

  testWidgets('captura o catálogo filtrado por categoria', (tester) async {
    await _pumpCatalog(tester);
    await tester.tap(find.byType(DropdownButton<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beleza').last);
    await tester.pumpAndSettle();
    expect(find.text('Lash Princess Mascara'), findsOneWidget);
    expect(find.text('Apple AirPods Max'), findsNothing);
    await expectLater(
      find.byType(CatalogoApp),
      matchesGoldenFile('goldens/filtro_categoria.png'),
    );
  });

  testWidgets('captura o formulário de cadastro', (tester) async {
    await _pumpCatalog(tester);
    await tester.tap(find.text('Novo produto'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CatalogoApp),
      matchesGoldenFile('goldens/cadastro_produto.png'),
    );
  });

  testWidgets('captura a aba de favoritos', (tester) async {
    final favorites = await _pumpCatalog(tester);
    await favorites.toggle(1);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CatalogoApp),
      matchesGoldenFile('goldens/favoritos.png'),
    );
  });

  testWidgets('captura a confirmação de exclusão', (tester) async {
    await _pumpCatalog(tester);
    await tester.tap(find.byTooltip('Mais opções').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir produto').first);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CatalogoApp),
      matchesGoldenFile('goldens/confirmar_exclusao.png'),
    );
  });
}

Future<FavoritesViewModel> _pumpCatalog(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(430, 932);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final sampleProducts = [
    _product(1, 'Lash Princess Mascara', 'beauty', 9.99),
    _product(2, 'Calvin Klein CK One', 'fragrances', 49.99),
    _product(3, 'Essence Mascara Set', 'beauty', 18.5),
    _product(4, 'Apple AirPods Max', 'mobile-accessories', 549.0),
  ];
  final productViewModel = ProductViewModel(
    ProductRepository(
      ProductService(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'products': sampleProducts.map((p) => p.toJson()).toList(),
                'total': sampleProducts.length,
                'skip': 0,
                'limit': 0,
              }),
              200,
            );
          }
          return http.Response('{}', 200);
        }),
      ),
    ),
  );
  final favoritesViewModel = FavoritesViewModel(_MemoryFavoritesRepository());
  await productViewModel.loadProducts();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: productViewModel),
        ChangeNotifierProvider.value(value: favoritesViewModel),
      ],
      child: const CatalogoApp(),
    ),
  );
  await tester.pumpAndSettle();
  return favoritesViewModel;
}

class _MemoryFavoritesRepository extends FavoritesRepository {
  final Set<int> _stored = {};

  @override
  Future<Set<int>> load() async => Set<int>.of(_stored);

  @override
  Future<void> save(Set<int> ids) async {
    _stored
      ..clear()
      ..addAll(ids);
  }
}

Product _product(int id, String title, String category, double price) {
  return Product(
    id: id,
    title: title,
    description: 'Amostra de produto para as capturas da interface.',
    price: price,
    category: category,
  );
}
