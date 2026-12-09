import 'package:shared_preferences/shared_preferences.dart';

/// Repository: guarda os ids dos produtos favoritos no aparelho.
class FavoritesRepository {
  static const String _key = 'favorite_product_ids';

  Future<Set<int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key) ?? const <String>[];
    return stored.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> save(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.map((id) => id.toString()).toList());
  }
}
