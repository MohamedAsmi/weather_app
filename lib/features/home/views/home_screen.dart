import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/config/theme_config.dart';
import '../../../core/routes/app_routes.dart';
import '../viewmodels/weather_viewmodel.dart';
import '../../favorites/viewmodels/favorites_viewmodel.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';
import '../widgets/weather_card.dart';
import '../widgets/weather_details_grid.dart';
import '../../../core/models/city.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<WeatherViewModel>();
      viewModel.loadWeatherByLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<WeatherViewModel>(
          builder: (context, viewModel, _) {
            return RefreshIndicator(
              onRefresh: () async {
                await viewModel.refresh();
              },
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(context, viewModel),
                  SliverToBoxAdapter(
                    child: _buildContent(context, viewModel),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildAppBar(BuildContext context, WeatherViewModel viewModel) {
    final favoritesViewModel = context.watch<FavoritesViewModel>();
    final weather = viewModel.currentWeather;

    final isFavorite = weather != null
        ? favoritesViewModel.isFavorite(weather.lat, weather.lon)
        : false;

    return SliverAppBar(
      floating: true,
      title: Text(
        weather?.cityName ?? 'Weather Mate',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      actions: [
        if (weather != null)
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? ThemeConfig.accentColor : null,
            ),
            onPressed: () {
              final city = City(
                name: weather.cityName,
                country: weather.country,
                state: '',
                lat: weather.lat,
                lon: weather.lon,
              );

              if (isFavorite) {
                favoritesViewModel.removeFavorite(city);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Removed from favorites')),
                );
              } else {
                favoritesViewModel.addFavorite(city);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to favorites')),
                );
              }
            },
          ),
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            Navigator.of(context).pushNamed(AppRoutes.search);
          },
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, WeatherViewModel viewModel) {
    if (viewModel.state == WeatherState.loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(48.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (viewModel.state == WeatherState.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: ThemeConfig.accentColor,
              ),
              const SizedBox(height: 16),
              Text(
                viewModel.errorMessage ?? 'An error occurred',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  viewModel.loadWeatherByLocation();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.currentWeather == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_searching,
                size: 64,
                color: ThemeConfig.primaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                'No weather data available',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  viewModel.loadWeatherByLocation();
                },
                icon: const Icon(Icons.my_location),
                label: const Text('Get Current Location'),
              ),
            ],
          ),
        ),
      );
    }

    final weather = viewModel.currentWeather!;
    final settings = context.watch<SettingsViewModel>();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WeatherCard(weather: weather, settings: settings),
          const SizedBox(height: 24),
          WeatherDetailsGrid(weather: weather, settings: settings),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.forecast,
                arguments: {
                  'cityName': weather.cityName,
                  'lat': weather.lat,
                  'lon': weather.lon,
                },
              );
            },
            icon: const Icon(Icons.calendar_today),
            label: const Text('5-Day Forecast'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: 0,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite),
          label: 'Favorites',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on home
            break;
          case 1:
            Navigator.of(context).pushNamed(AppRoutes.favorites);
            break;
          case 2:
            Navigator.of(context).pushNamed(AppRoutes.settings);
            break;
        }
      },
    );
  }
}
