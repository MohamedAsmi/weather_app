import 'package:flutter/material.dart';
import '../../../core/models/city.dart';
import '../../../core/models/weather.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/weather_api_service.dart';

enum FavoritesState { initial, loading, loaded, error }

class FavoritesViewModel extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final WeatherApiService _apiService = WeatherApiService();

  FavoritesState _state = FavoritesState.initial;
  List<City> _favoriteCities = [];
  Map<String, Weather> _favoritesWeather = {};
  String? _errorMessage;

  FavoritesState get state => _state;
  List<City> get favoriteCities => _favoriteCities;
  Map<String, Weather> get favoritesWeather => _favoritesWeather;
  String? get errorMessage => _errorMessage;

  FavoritesViewModel() {
    loadFavorites();
  }

  void loadFavorites() {
    _favoriteCities = _storageService.getFavorites();
    _state = FavoritesState.loaded;
    notifyListeners();

    // Load weather for favorites
    if (_favoriteCities.isNotEmpty) {
      loadFavoritesWeather();
    }
  }

  Future<void> loadFavoritesWeather() async {
    _state = FavoritesState.loading;
    notifyListeners();

    try {
      _favoritesWeather.clear();
      for (var city in _favoriteCities) {
        try {
          final weather = await _apiService.getCurrentWeatherByCoordinates(
            city.lat,
            city.lon,
          );
          _favoritesWeather['${city.lat}_${city.lon}'] = weather;
        } catch (e) {
          // Skip cities that fail
          continue;
        }
      }
      _state = FavoritesState.loaded;
    } catch (e) {
      _state = FavoritesState.error;
      _errorMessage = 'Failed to load favorites weather: $e';
    }
    notifyListeners();
  }

  Future<void> addFavorite(City city) async {
    await _storageService.addFavorite(city);
    loadFavorites();
  }

  Future<void> removeFavorite(City city) async {
    await _storageService.removeFavorite(city);
    loadFavorites();
  }

  bool isFavorite(double lat, double lon) {
    return _storageService.isFavorite(lat, lon);
  }

  Weather? getWeatherForCity(City city) {
    return _favoritesWeather['${city.lat}_${city.lon}'];
  }
}
