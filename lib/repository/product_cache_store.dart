import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/product.dart';

/// Estado local necessário para manter CRUD e catálogo entre inicializações.
class ProductCache {
  const ProductCache({
    this.cachedProducts = const [],
    this.overrides = const {},
    this.deletedIds = const {},
    this.createdIds = const {},
  });

  final List<Product> cachedProducts;
  final Map<int, Product> overrides;
  final Set<int> deletedIds;
  final Set<int> createdIds;

  factory ProductCache.fromJson(Map<String, dynamic> json) {
    List<Product> readProducts(Object? value) {
      if (value is! List) return const [];
      return value
          .whereType<Map>()
          .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    Set<int> readIds(Object? value) {
      if (value is! List) return {};
      return value.map((id) => int.tryParse('$id')).whereType<int>().toSet();
    }

    final overrides = {
      for (final product in readProducts(json['overrides']))
        product.id: product,
    };

    return ProductCache(
      cachedProducts: readProducts(json['cachedProducts']),
      overrides: overrides,
      deletedIds: readIds(json['deletedIds']),
      createdIds: readIds(json['createdIds']),
    );
  }

  Map<String, dynamic> toJson() => {
    'cachedProducts': cachedProducts
        .map((product) => product.toJson())
        .toList(),
    'overrides': overrides.values.map((product) => product.toJson()).toList(),
    'deletedIds': deletedIds.toList(),
    'createdIds': createdIds.toList(),
  };

  ProductCache copyWith({
    List<Product>? cachedProducts,
    Map<int, Product>? overrides,
    Set<int>? deletedIds,
    Set<int>? createdIds,
  }) {
    return ProductCache(
      cachedProducts: cachedProducts ?? this.cachedProducts,
      overrides: overrides ?? this.overrides,
      deletedIds: deletedIds ?? this.deletedIds,
      createdIds: createdIds ?? this.createdIds,
    );
  }
}

/// Persiste a cópia do catálogo e as alterações locais usando SharedPreferences.
class ProductCacheStore {
  const ProductCacheStore();

  static const String _key = 'product_catalog_cache_v1';

  Future<ProductCache> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded == null) return const ProductCache();

    try {
      return ProductCache.fromJson(jsonDecode(encoded) as Map<String, dynamic>);
    } on FormatException {
      return const ProductCache();
    } on TypeError {
      return const ProductCache();
    }
  }

  Future<void> save(ProductCache cache) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(cache.toJson()));
  }
}
