import 'package:flutter/foundation.dart';

import '../model/product.dart';
import '../repository/product_repository.dart';
import '../utils/api_exception.dart';

enum ProductSort {
  none('Padrão'),
  nameAsc('Nome (A–Z)'),
  priceAsc('Menor preço'),
  priceDesc('Maior preço');

  const ProductSort(this.label);

  final String label;
}

class _RemovedItem {
  const _RemovedItem(this.product, this.index);

  final Product product;
  final int index;
}

/// ViewModel: estado e comandos do CRUD de produtos.
/// As Views observam este objeto via Provider e nunca falam com a API.
class ProductViewModel extends ChangeNotifier {
  ProductViewModel(this._repository);

  static const List<String> _fallbackCategories = [
    'beauty',
    'fragrances',
    'furniture',
    'groceries',
  ];

  final ProductRepository _repository;
  final List<Product> _products = [];

  bool _isLoading = false;
  String? _errorMessage;
  ProductSort _sort = ProductSort.none;
  int _lastId = 0;
  _RemovedItem? _lastRemoved;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ProductSort get sort => _sort;

  /// Lista já ordenada conforme a opção escolhida.
  List<Product> get products {
    final list = List<Product>.of(_products);
    switch (_sort) {
      case ProductSort.none:
        break;
      case ProductSort.nameAsc:
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case ProductSort.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  /// Categorias existentes (usadas no formulário).
  List<String> get categories {
    final found =
        _products
            .map((p) => p.category)
            .where((c) => c.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return found.isEmpty ? _fallbackCategories : found;
  }

  void setSort(ProductSort value) {
    if (_sort == value) return;
    _sort = value;
    notifyListeners();
  }

  /// Regra usada na validação: não aceitar títulos repetidos.
  bool titleExists(String title, {int? ignoreId}) {
    final normalized = title.trim().toLowerCase();
    return _products.any(
      (p) => p.id != ignoreId && p.title.trim().toLowerCase() == normalized,
    );
  }

  // ---------------------------------------------------------------- READ

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loaded = await _repository.fetchAll();
      _products
        ..clear()
        ..addAll(loaded);
      _lastId = loaded.fold<int>(0, (max, p) => p.id > max ? p.id : max);
      _lastRemoved = null;
    } catch (e) {
      _errorMessage = _messageFrom(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  // -------------------------------------------------------------- CREATE

  /// Devolve a mensagem de erro, ou null quando deu certo.
  Future<String?> addProduct({
    required String title,
    required double price,
    required String category,
    required String description,
  }) async {
    final draft = Product(
      id: ++_lastId,
      title: title,
      description: description,
      price: price,
      category: category,
    );

    try {
      final saved = await _repository.create(draft);
      if (saved.id > _lastId) _lastId = saved.id;
      _products.insert(0, saved);
      notifyListeners();
      return null;
    } catch (e) {
      return _messageFrom(e);
    }
  }

  // -------------------------------------------------------------- UPDATE

  Future<String?> updateProduct(Product updated) async {
    try {
      await _repository.update(updated);
      final index = _products.indexWhere((p) => p.id == updated.id);
      if (index != -1) {
        _products[index] = updated;
        notifyListeners();
      }
      return null;
    } catch (e) {
      return _messageFrom(e);
    }
  }

  // -------------------------------------------------------------- DELETE

  /// Remove da lista na hora (a tela atualiza) e confirma na API em seguida.
  /// Se a API falhar, o item volta para a posição original.
  Future<String?> removeProduct(Product product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return null;

    _products.removeAt(index);
    _lastRemoved = _RemovedItem(product, index);
    notifyListeners();

    try {
      await _repository.delete(product.id);
      return null;
    } catch (e) {
      _products.insert(_safeIndex(index), product);
      _lastRemoved = null;
      notifyListeners();
      return _messageFrom(e);
    }
  }

  /// Desfaz a última exclusão (ação "Desfazer" do SnackBar).
  Future<String?> undoRemove() async {
    final removed = _lastRemoved;
    if (removed == null) return null;
    _lastRemoved = null;

    _products.insert(_safeIndex(removed.index), removed.product);
    notifyListeners();

    try {
      await _repository.create(removed.product, preserveLocalId: true);
      return null;
    } catch (e) {
      _products.removeWhere((p) => p.id == removed.product.id);
      notifyListeners();
      return _messageFrom(e);
    }
  }

  /// Garante que o índice de reinserção existe na lista.
  int _safeIndex(int index) =>
      index > _products.length ? _products.length : index;

  String _messageFrom(Object error) {
    if (error is ApiException) return error.message;
    return 'Não foi possível conectar à API. Verifique sua internet.';
  }
}
