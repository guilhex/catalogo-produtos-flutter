import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/product.dart';
import '../../utils/category_labels.dart';
import '../../viewmodel/product_viewmodel.dart';
import '../widgets/product_grid.dart';
import '../widgets/state_views.dart';
import 'product_form_page.dart';

/// Aba principal do catálogo, com busca, ordenação e ações explícitas.
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _searchController = TextEditingController();
  String _searchText = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final allProducts = vm.products;
    final categories = vm.categories;
    final query = _searchText.trim().toLowerCase();
    final products = allProducts.where((product) {
      final matchesSearch =
          query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          CategoryLabels.label(product.category).toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == null || product.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    if (vm.isLoading && allProducts.isEmpty) return const LoadingView();
    if (vm.errorMessage != null && allProducts.isEmpty) {
      return ErrorView(message: vm.errorMessage!, onRetry: vm.loadProducts);
    }

    return Column(
      children: [
        _CatalogBanner(total: allProducts.length),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchText = value),
            decoration: InputDecoration(
              hintText: 'Buscar produto ou categoria',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchText.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchText = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        _CategoryFilters(
          categories: categories,
          selectedCategory: _selectedCategory,
          onSelected: (category) =>
              setState(() => _selectedCategory = category),
        ),
        _CatalogControls(
          total: products.length,
          sort: vm.sort,
          isRefreshing: vm.isLoading,
          onSortChanged: vm.setSort,
        ),
        if (vm.errorMessage != null)
          MaterialBanner(
            content: Text('Não foi possível atualizar: ${vm.errorMessage}'),
            leading: const Icon(Icons.cloud_off_outlined),
            actions: [
              TextButton(
                onPressed: vm.loadProducts,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        Expanded(
          child: products.isEmpty
              ? EmptyView(
                  icon: _searchText.isEmpty
                      ? Icons.inventory_2_outlined
                      : Icons.search_off,
                  message: _searchText.isEmpty
                      ? 'O catálogo está vazio.\nUse o botão “Novo produto” para começar.'
                      : 'Não encontramos produtos para essa busca.',
                )
              : RefreshIndicator(
                  onRefresh: vm.loadProducts,
                  child: ProductGrid(
                    products: products,
                    physics: const AlwaysScrollableScrollPhysics(),
                    onEdit: _openEditForm,
                    onDelete: _confirmDelete,
                  ),
                ),
        ),
      ],
    );
  }

  void _openEditForm(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductFormPage(product: product)),
    );
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Excluir este produto?'),
        content: Text(
          '“${product.title}” será removido deste aparelho. A alteração '
          'continuará salva quando você abrir o app novamente.\n\n'
          'Você ainda poderá desfazer a ação logo depois.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Manter produto'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.delete),
            label: const Text('Excluir produto'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _deleteProduct(product);
  }

  Future<void> _deleteProduct(Product product) async {
    final error = await context.read<ProductViewModel>().removeProduct(product);
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: const Text('Produto removido deste aparelho.'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () async {
            final undoError = await context
                .read<ProductViewModel>()
                .undoRemove();
            if (undoError != null && mounted) {
              messenger.showSnackBar(SnackBar(content: Text(undoError)));
            }
          },
        ),
      ),
    );
  }
}

class _CatalogBanner extends StatelessWidget {
  const _CatalogBanner({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Seu catálogo',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Explore, organize e cadastre produtos',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Text(
                '$total',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'itens',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CatalogControls extends StatelessWidget {
  const _CatalogControls({
    required this.total,
    required this.sort,
    required this.isRefreshing,
    required this.onSortChanged,
  });

  final int total;
  final ProductSort sort;
  final bool isRefreshing;
  final ValueChanged<ProductSort> onSortChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  '$total produtos',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                if (isRefreshing) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.sort, size: 18),
          const SizedBox(width: 4),
          DropdownButton<ProductSort>(
            value: sort,
            underline: const SizedBox.shrink(),
            items: ProductSort.values
                .map(
                  (option) => DropdownMenuItem(
                    value: option,
                    child: Text(option.label),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onSortChanged(value);
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizedCategories = List<String>.of(categories)
      ..sort(
        (first, second) =>
            CategoryLabels.label(first).compareTo(CategoryLabels.label(second)),
      );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              'Filtrar por categoria',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.filter_list,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String?>(
                    value: selectedCategory,
                    isExpanded: true,
                    menuMaxHeight: 360,
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Todas as categorias'),
                      ),
                      ...localizedCategories.map(
                        (category) => DropdownMenuItem<String?>(
                          value: category,
                          child: Text(
                            CategoryLabels.label(category),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: onSelected,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
