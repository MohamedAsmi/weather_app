import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';

class SettingsViewModel extends ChangeNotifier {
  final StorageService _storageService = StorageService();

  String _temperatureUnit = 'celsius';
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;

  String get temperatureUnit => _temperatureUnit;
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;

  SettingsViewModel() {
    _loadSettings();
  }

  void _loadSettings() {
    _temperatureUnit = _storageService.getTemperatureUnit();

    final themeModeStr = _storageService.getThemeMode();
    _themeMode = _getThemeModeFromString(themeModeStr);

    _notificationsEnabled = _storageService.getNotificationsEnabled();
    notifyListeners();
  }

  Future<void> setTemperatureUnit(String unit) async {
    _temperatureUnit = unit;
    await _storageService.setTemperatureUnit(unit);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storageService.setThemeMode(_getStringFromThemeMode(mode));
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    await _storageService.setNotificationsEnabled(enabled);
    notifyListeners();
  }

  ThemeMode _getThemeModeFromString(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _getStringFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }

  String getTemperatureDisplay(double temp) {
    switch (_temperatureUnit) {
      case 'fahrenheit':
        return '${(temp * 9 / 5 + 32).round()}°F';
      case 'kelvin':
        return '${(temp + 273.15).round()}K';
      default:
        return '${temp.round()}°C';
    }
  }
}
