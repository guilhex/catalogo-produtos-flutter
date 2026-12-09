import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/favorites_viewmodel.dart';
import '../../viewmodel/product_viewmodel.dart';
import '../widgets/product_grid.dart';
import '../widgets/state_views.dart';

/// Aba "Favoritos": produtos marcados com o coração.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductViewModel>().products;
    final favorites = context.watch<FavoritesViewModel>();
    final favoriteProducts = products
        .where((p) => favorites.isFavorite(p.id))
        .toList();

    if (favoriteProducts.isEmpty) {
      return const EmptyView(
        icon: Icons.favorite_border,
        message: 'Nenhum favorito ainda.\nToque no coração de um produto.',
      );
    }

    return ProductGrid(products: favoriteProducts);
  }
}
