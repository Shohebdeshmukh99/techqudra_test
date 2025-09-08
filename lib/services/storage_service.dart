import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _favoritesKey = 'favorite_users';

  static Future<Set<int>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favoritesKey);
    return ids?.map(int.parse).toSet() ?? {};
  }

  static Future<void> saveFavorites(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final strIds = ids.map((id) => id.toString()).toList();
    await prefs.setStringList(_favoritesKey, strIds);
  }
}
