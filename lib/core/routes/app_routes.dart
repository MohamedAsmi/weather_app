import 'package:flutter/material.dart';
import '../../features/splash/views/splash_screen.dart';
import '../../features/home/views/home_screen.dart';
import '../../features/search/views/search_screen.dart';
import '../../features/favorites/views/favorites_screen.dart';
import '../../features/forecast/views/forecast_screen.dart';
import '../../features/settings/views/settings_screen.dart';
import '../../features/weather_details/views/weather_details_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String search = '/search';
  static const String favorites = '/favorites';
  static const String forecast = '/forecast';
  static const String settings = '/settings';
  static const String weatherDetails = '/weather-details';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case search:
        return MaterialPageRoute(builder: (_) => const SearchScreen());
      case favorites:
        return MaterialPageRoute(builder: (_) => const FavoritesScreen());
      case forecast:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ForecastScreen(
            cityName: args?['cityName'] ?? 'London',
            lat: args?['lat'] ?? 51.5074,
            lon: args?['lon'] ?? -0.1278,
          ),
        );
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case weatherDetails:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => WeatherDetailsScreen(weatherData: args),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${routeSettings.name}'),
            ),
          ),
        );
    }
  }
}
