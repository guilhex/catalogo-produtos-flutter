import 'package:flutter/material.dart';

import '../../model/product.dart';
import 'product_card.dart';

/// Grade responsiva de produtos para telas pequenas e grandes.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    this.onEdit,
    this.onDelete,
    this.physics,
  });

  final List<Product> products;
  final ValueChanged<Product>? onEdit;
  final ValueChanged<Product>? onDelete;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: physics,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisExtent: 310,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final card = ProductCard(
          product: product,
          onEdit: onEdit == null ? null : () => onEdit!(product),
          onDelete: onDelete == null ? null : () => onDelete!(product),
        );

        return KeyedSubtree(key: ValueKey(product.id), child: card);
      },
    );
  }
}
