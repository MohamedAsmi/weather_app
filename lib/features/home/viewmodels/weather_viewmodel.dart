import 'package:flutter/material.dart';
import '../../../core/models/weather.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/weather_api_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/exceptions.dart';

enum WeatherState { initial, loading, loaded, error }

class WeatherViewModel extends ChangeNotifier {
  final WeatherApiService _apiService = WeatherApiService();
  final LocationService _locationService = LocationService();
  final StorageService _storageService = StorageService();

  WeatherState _state = WeatherState.initial;
  Weather? _currentWeather;
  String? _errorMessage;
  bool _isLoadingLocation = false;

  WeatherState get state => _state;
  Weather? get currentWeather => _currentWeather;
  String? get errorMessage => _errorMessage;
  bool get isLoadingLocation => _isLoadingLocation;

  // Load weather by city name
  Future<void> loadWeatherByCity(String cityName) async {
    _state = WeatherState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check cache first
      final cached = _storageService.getCachedData('weather_$cityName');
      if (cached != null) {
        _currentWeather = Weather.fromJson(cached);
        _state = WeatherState.loaded;
        notifyListeners();
        return;
      }

      _currentWeather = await _apiService.getCurrentWeatherByCity(cityName);

      // Cache the result
      await _storageService.cacheData(
        'weather_$cityName',
        _currentWeather!.toJson(),
      );

      _state = WeatherState.loaded;
    } on CityNotFoundException catch (e) {
      _state = WeatherState.error;
      _errorMessage = e.toString();
    } on NetworkException catch (e) {
      _state = WeatherState.error;
      _errorMessage = e.toString();
    } catch (e) {
      _state = WeatherState.error;
      _errorMessage = 'An unexpected error occurred: $e';
    }
    notifyListeners();
  }

  // Load weather by current location
  Future<void> loadWeatherByLocation() async {
    _isLoadingLocation = true;
    _state = WeatherState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentLocation();
      _currentWeather = await _apiService.getCurrentWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      // Cache the result
      await _storageService.cacheData(
        'weather_location',
        _currentWeather!.toJson(),
      );

      _state = WeatherState.loaded;
    } on LocationException catch (e) {
      // If location services/permissions fail, fall back to a default city
      try {
        await loadWeatherByCity(AppConfig.defaultCity);
        // loadWeatherByCity sets state and notifies listeners
        _isLoadingLocation = false;
        return;
      } catch (fallbackError) {
        _state = WeatherState.error;
        _errorMessage = e.toString();
      }
    } on NetworkException catch (e) {
      _state = WeatherState.error;
      _errorMessage = e.toString();
    } catch (e) {
      _state = WeatherState.error;
      _errorMessage = 'An unexpected error occurred: $e';
    }

    _isLoadingLocation = false;
    notifyListeners();
  }

  // Load weather by coordinates
  Future<void> loadWeatherByCoordinates(double lat, double lon) async {
    _state = WeatherState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentWeather =
          await _apiService.getCurrentWeatherByCoordinates(lat, lon);
      _state = WeatherState.loaded;
    } catch (e) {
      _state = WeatherState.error;
      _errorMessage = 'Failed to load weather: $e';
    }
    notifyListeners();
  }

  // Refresh current weather
  Future<void> refresh() async {
    if (_currentWeather != null) {
      await loadWeatherByCoordinates(
        _currentWeather!.lat,
        _currentWeather!.lon,
      );
    }
  }
}
