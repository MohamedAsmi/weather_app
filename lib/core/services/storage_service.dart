import 'package:hive/hive.dart';
import '../models/city.dart';
import '../config/app_config.dart';

class StorageService {
  final Box _favoritesBox = Hive.box('favorites');
  final Box _settingsBox = Hive.box('settings');
  final Box _cacheBox = Hive.box('cache');

  // Favorites Management
  Future<void> addFavorite(City city) async {
    final favorites = getFavorites();

    // Check if already exists
    final exists = favorites.any(
      (c) => c.lat == city.lat && c.lon == city.lon,
    );

    if (!exists) {
      favorites.add(city);
      await _saveFavorites(favorites);
    }
  }

  Future<void> removeFavorite(City city) async {
    final favorites = getFavorites();
    favorites.removeWhere(
      (c) => c.lat == city.lat && c.lon == city.lon,
    );
    await _saveFavorites(favorites);
  }

  bool isFavorite(double lat, double lon) {
    final favorites = getFavorites();
    return favorites.any((c) => c.lat == lat && c.lon == lon);
  }

  List<City> getFavorites() {
    final favoritesJson = _favoritesBox.get('cities', defaultValue: []);
    if (favoritesJson is List) {
      return favoritesJson
          .map((item) => City.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  Future<void> _saveFavorites(List<City> favorites) async {
    final favoritesJson = favorites.map((c) => c.toJson()).toList();
    await _favoritesBox.put('cities', favoritesJson);
  }

  // Settings Management
  Future<void> setTemperatureUnit(String unit) async {
    await _settingsBox.put('temperatureUnit', unit);
  }

  String getTemperatureUnit() {
    return _settingsBox.get('temperatureUnit', defaultValue: 'celsius');
  }

  Future<void> setThemeMode(String mode) async {
    await _settingsBox.put('themeMode', mode);
  }

  String getThemeMode() {
    return _settingsBox.get('themeMode', defaultValue: 'system');
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _settingsBox.put('notificationsEnabled', enabled);
  }

  bool getNotificationsEnabled() {
    return _settingsBox.get('notificationsEnabled', defaultValue: true);
  }

  // Cache Management
  Future<void> cacheData(String key, dynamic data) async {
    await _cacheBox.put(key, {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  dynamic getCachedData(String key) {
    final cached = _cacheBox.get(key);
    if (cached != null) {
      final timestamp = cached['timestamp'] as int;
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);

      // Check if cache is still valid
      if (DateTime.now().difference(cacheTime) < AppConfig.cacheDuration) {
        return cached['data'];
      }
    }
    return null;
  }

  Future<void> clearCache() async {
    await _cacheBox.clear();
  }
}
