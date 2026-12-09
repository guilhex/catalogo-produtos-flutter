import '../model/product.dart';
import '../service/product_service.dart';
import 'product_cache_store.dart';

/// Repository que combina a fonte remota com alterações persistidas no aparelho.
/// A DummyJSON simula as escritas; o cache conserva o CRUD entre sessões.
class ProductRepository {
  ProductRepository(
    this._service, {
    this._cacheStore = const ProductCacheStore(),
  });

  final ProductService _service;
  final ProductCacheStore _cacheStore;
  final Set<int> _localIds = {};

  Future<List<Product>> fetchAll() async {
    final cache = await _cacheStore.load();
    _localIds
      ..clear()
      ..addAll(cache.createdIds);

    final List<Product> remoteProducts;
    try {
      remoteProducts = await _service.fetchProducts();
    } catch (_) {
      if (cache.cachedProducts.isNotEmpty) return cache.cachedProducts;
      rethrow;
    }

    final merged = {for (final product in remoteProducts) product.id: product};
    merged.addAll(cache.overrides);
    for (final id in cache.deletedIds) {
      merged.remove(id);
    }
    final products = merged.values.toList();
    await _cacheStore.save(cache.copyWith(cachedProducts: products));
    return products;
  }

  Future<Product> create(
    Product product, {
    bool preserveLocalId = false,
  }) async {
    final cache = await _cacheStore.load();
    final responseProduct = await _service.createProduct(product);
    final saved = preserveLocalId ? product : responseProduct;
    _localIds.add(saved.id);

    final overrides = {...cache.overrides, saved.id: saved};
    final deletedIds = {...cache.deletedIds}..remove(saved.id);
    final createdIds = {...cache.createdIds, saved.id};
    await _cacheStore.save(
      cache.copyWith(
        cachedProducts: _upsert(cache.cachedProducts, saved),
        overrides: overrides,
        deletedIds: deletedIds,
        createdIds: createdIds,
      ),
    );
    return saved;
  }

  Future<void> update(Product product) async {
    final cache = await _cacheStore.load();
    if (!_localIds.contains(product.id)) {
      await _service.updateProduct(product);
    }

    await _cacheStore.save(
      cache.copyWith(
        cachedProducts: _upsert(cache.cachedProducts, product),
        overrides: {...cache.overrides, product.id: product},
      ),
    );
  }

  Future<void> delete(int id) async {
    final cache = await _cacheStore.load();
    if (!_localIds.contains(id)) await _service.deleteProduct(id);

    final overrides = {...cache.overrides}..remove(id);
    final createdIds = {...cache.createdIds}..remove(id);
    final cachedProducts = cache.cachedProducts
        .where((product) => product.id != id)
        .toList();
    _localIds.remove(id);

    await _cacheStore.save(
      cache.copyWith(
        cachedProducts: cachedProducts,
        overrides: overrides,
        deletedIds: {...cache.deletedIds, id},
        createdIds: createdIds,
      ),
    );
  }

  List<Product> _upsert(List<Product> products, Product product) {
    final result = List<Product>.of(products);
    final index = result.indexWhere((item) => item.id == product.id);
    if (index == -1) {
      result.add(product);
    } else {
      result[index] = product;
    }
    return result;
  }
}
