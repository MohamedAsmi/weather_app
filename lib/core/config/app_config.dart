class AppConfig {
  static const String appName = 'Weather App';
  static const String apiKey =
      'f1dd82a83ced81c37f28c217c776a064'; // Replace with your API key
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String geoUrl = 'https://api.openweathermap.org/geo/1.0';

  // Cache duration
  static const Duration cacheDuration = Duration(minutes: 30);

  // Default values
  static const String defaultCity = 'Sri Lanka';
  static const String defaultUnit = 'metric'; // metric, imperial, standard
}
