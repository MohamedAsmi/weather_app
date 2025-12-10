import 'package:flutter/material.dart';
import '../../../core/models/city.dart';
import '../../../core/services/weather_api_service.dart';

enum SearchState { initial, searching, loaded, error }

class SearchViewModel extends ChangeNotifier {
  final WeatherApiService _apiService = WeatherApiService();

  SearchState _state = SearchState.initial;
  List<City> _searchResults = [];
  String? _errorMessage;

  SearchState get state => _state;
  List<City> get searchResults => _searchResults;
  String? get errorMessage => _errorMessage;

  Future<void> searchCities(String query) async {
    if (query.isEmpty) {
      _state = SearchState.initial;
      _searchResults = [];
      notifyListeners();
      return;
    }

    _state = SearchState.searching;
    _errorMessage = null;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchCities(query, limit: 10);
      _state = SearchState.loaded;
    } catch (e) {
      _state = SearchState.error;
      _errorMessage = 'Search failed: $e';
      _searchResults = [];
    }
    notifyListeners();
  }

  void clearSearch() {
    _state = SearchState.initial;
    _searchResults = [];
    _errorMessage = null;
    notifyListeners();
  }
}
