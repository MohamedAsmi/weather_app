import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/weather.dart';
import '../models/forecast.dart';
import '../models/city.dart';
import '../utils/exceptions.dart';

class WeatherApiService {
  final String _baseUrl = AppConfig.baseUrl;
  final String _geoUrl = AppConfig.geoUrl;
  final String _apiKey = AppConfig.apiKey;

  // Get current weather by city name
  Future<Weather> getCurrentWeatherByCity(String cityName) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=${AppConfig.defaultUnit}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        throw CityNotFoundException('City not found: $cityName');
      } else {
        throw ApiException(
            'Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      if (e is CityNotFoundException || e is ApiException) {
        rethrow;
      }
      throw NetworkException('Network error: $e');
    }
  }

  // Get current weather by coordinates
  Future<Weather> getCurrentWeatherByCoordinates(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=${AppConfig.defaultUnit}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      } else {
        throw ApiException(
            'Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw NetworkException('Network error: $e');
    }
  }

  // Get 5-day forecast
  Future<Forecast> getForecast(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=${AppConfig.defaultUnit}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Forecast.fromJson(data);
      } else {
        throw ApiException(
            'Failed to load forecast data: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw NetworkException('Network error: $e');
    }
  }

  // Search cities by name
  Future<List<City>> searchCities(String query, {int limit = 5}) async {
    try {
      final url = Uri.parse(
        '$_geoUrl/direct?q=$query&limit=$limit&appid=$_apiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => City.fromJson(item)).toList();
      } else {
        throw ApiException('Failed to search cities: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw NetworkException('Network error: $e');
    }
  }

  // Get city by coordinates (reverse geocoding)
  Future<City> getCityByCoordinates(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_geoUrl/reverse?lat=$lat&lon=$lon&limit=1&appid=$_apiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          return City.fromJson(data[0]);
        } else {
          throw CityNotFoundException('No city found at coordinates');
        }
      } else {
        throw ApiException('Failed to get city: ${response.statusCode}');
      }
    } catch (e) {
      if (e is CityNotFoundException || e is ApiException) rethrow;
      throw NetworkException('Network error: $e');
    }
  }

  // Get multiple weather data for multiple cities
  Future<List<Weather>> getMultipleCitiesWeather(List<City> cities) async {
    final List<Weather> weatherList = [];

    for (var city in cities) {
      try {
        final weather =
            await getCurrentWeatherByCoordinates(city.lat, city.lon);
        weatherList.add(weather);
      } catch (e) {
        // Skip cities that fail to load
        continue;
      }
    }

    return weatherList;
  }
}
