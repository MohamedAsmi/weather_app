import 'package:flutter/material.dart';
import '../../../core/models/forecast.dart';
import '../../../core/services/weather_api_service.dart';

enum ForecastState { initial, loading, loaded, error }

class ForecastViewModel extends ChangeNotifier {
  final WeatherApiService _apiService = WeatherApiService();

  ForecastState _state = ForecastState.initial;
  Forecast? _forecast;
  String? _errorMessage;

  ForecastState get state => _state;
  Forecast? get forecast => _forecast;
  String? get errorMessage => _errorMessage;

  Future<void> loadForecast(double lat, double lon) async {
    _state = ForecastState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _forecast = await _apiService.getForecast(lat, lon);
      _state = ForecastState.loaded;
    } catch (e) {
      _state = ForecastState.error;
      _errorMessage = 'Failed to load forecast: $e';
    }
    notifyListeners();
  }

  List<ForecastItem> getDailyForecast() {
    if (_forecast == null) return [];

    final Map<String, ForecastItem> dailyMap = {};

    for (var item in _forecast!.items) {
      final dateKey =
          '${item.dateTime.year}-${item.dateTime.month}-${item.dateTime.day}';

      // Keep the item closest to 12:00 PM for each day
      if (!dailyMap.containsKey(dateKey)) {
        dailyMap[dateKey] = item;
      } else {
        final existing = dailyMap[dateKey]!;
        final existingDiff = (existing.dateTime.hour - 12).abs();
        final newDiff = (item.dateTime.hour - 12).abs();

        if (newDiff < existingDiff) {
          dailyMap[dateKey] = item;
        }
      }
    }

    return dailyMap.values.toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<ForecastItem> getHourlyForecast({int hours = 24}) {
    if (_forecast == null) return [];

    final now = DateTime.now();
    return _forecast!.items
        .where((item) => item.dateTime.isAfter(now))
        .take(hours ~/ 3)
        .toList();
  }
}
