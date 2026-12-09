import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/product.dart';
import '../../utils/category_labels.dart';
import '../../viewmodel/favorites_viewmodel.dart';

/// Cartão de catálogo reutilizado na lista principal e nos favoritos.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onEdit,
    this.onDelete,
  });

  final Product product;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isFavorite = context.select<FavoritesViewModel, bool>(
      (favorites) => favorites.isFavorite(product.id),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      elevation: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _Thumbnail(url: product.thumbnail, category: product.category),
                Positioned(
                  left: 10,
                  top: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Text(
                        CategoryLabels.label(product.category),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Material(
                    color: colors.surface.withValues(alpha: 0.94),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: isFavorite
                          ? 'Remover dos favoritos'
                          : 'Adicionar aos favoritos',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? colors.error : colors.primary,
                      ),
                      onPressed: () =>
                          context.read<FavoritesViewModel>().toggle(product.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _priceLabel(product.price),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      if (onEdit != null || onDelete != null)
                        PopupMenuButton<_ProductAction>(
                          tooltip: 'Mais opções',
                          icon: const Icon(Icons.more_vert),
                          padding: EdgeInsets.zero,
                          onSelected: (action) {
                            if (action == _ProductAction.edit) onEdit?.call();
                            if (action == _ProductAction.delete) {
                              onDelete?.call();
                            }
                          },
                          itemBuilder: (context) => [
                            if (onEdit != null)
                              const PopupMenuItem(
                                value: _ProductAction.edit,
                                child: ListTile(
                                  leading: Icon(Icons.edit_outlined),
                                  title: Text('Editar produto'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            if (onDelete != null)
                              PopupMenuItem(
                                value: _ProductAction.delete,
                                child: ListTile(
                                  leading: Icon(
                                    Icons.delete_outline,
                                    color: colors.error,
                                  ),
                                  title: const Text('Excluir produto'),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _priceLabel(double price) =>
      'US\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}';
}

enum _ProductAction { edit, delete }

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url, required this.category});

  final String url;
  final String category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (url.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.primaryContainer, colors.tertiaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(
            _categoryIcon,
            size: 56,
            color: colors.primary.withValues(alpha: 0.72),
          ),
        ),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }

  IconData get _categoryIcon => switch (category) {
    'beauty' || 'skin-care' || 'fragrances' => Icons.spa_outlined,
    'groceries' => Icons.shopping_basket_outlined,
    'furniture' || 'home-decoration' => Icons.chair_outlined,
    'smartphones' || 'mobile-accessories' => Icons.devices_outlined,
    'laptops' => Icons.laptop_outlined,
    'sunglasses' => Icons.wb_sunny_outlined,
    _ => Icons.inventory_2_outlined,
  };
}
