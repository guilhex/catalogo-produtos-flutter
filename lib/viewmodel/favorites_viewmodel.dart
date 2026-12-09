import 'package:flutter/foundation.dart';

import '../repository/favorites_repository.dart';

/// ViewModel: estado dos favoritos (guardados no aparelho).
class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel(this._repository);

  final FavoritesRepository _repository;
  final Set<int> _ids = {};

  bool isFavorite(int productId) => _ids.contains(productId);

  Future<void> load() async {
    try {
      final stored = await _repository.load();
      _ids
        ..clear()
        ..addAll(stored);
      notifyListeners();
    } catch (_) {
      // Sem favoritos salvos: o app segue funcionando normalmente.
    }
  }

  Future<void> toggle(int productId) async {
    if (!_ids.remove(productId)) {
      _ids.add(productId);
    }
    notifyListeners();

    try {
      await _repository.save(_ids);
    } catch (_) {
      // Falha ao salvar: o favorito vale até fechar o app.
    }
  }
}
