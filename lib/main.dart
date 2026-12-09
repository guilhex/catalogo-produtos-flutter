import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repository/favorites_repository.dart';
import 'repository/product_repository.dart';
import 'service/product_service.dart';
import 'view/pages/home_page.dart';
import 'viewmodel/favorites_viewmodel.dart';
import 'viewmodel/product_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final productRepository = ProductRepository(ProductService());
  final favoritesRepository = FavoritesRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductViewModel(productRepository)..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesViewModel(favoritesRepository)..load(),
        ),
      ],
      child: const CatalogoApp(),
    ),
  );
}

class CatalogoApp extends StatelessWidget {
  const CatalogoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de Produtos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF157A78),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        appBarTheme: const AppBarTheme(centerTitle: false),
        cardTheme: CardThemeData(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
