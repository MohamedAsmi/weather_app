import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/favorites_viewmodel.dart';
import '../../home/viewmodels/weather_viewmodel.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesViewModel>().loadFavoritesWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Cities'),
      ),
      body: Consumer<FavoritesViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.favoriteCities.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favorite cities yet',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add cities from the search',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await viewModel.loadFavoritesWeather();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: viewModel.favoriteCities.length,
              itemBuilder: (context, index) {
                final city = viewModel.favoriteCities[index];
                final weather = viewModel.getWeatherForCity(city);

                return Card(
                  // margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: weather != null
                        ? Image.network(
                            'https://openweathermap.org/img/wn/${weather.icon}@2x.png',
                            width: 50,
                            height: 50,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.wb_sunny, size: 50);
                            },
                          )
                        : const Icon(Icons.location_city, size: 50),
                    title: Text(
                      city.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(city.fullName),
                        if (weather != null) ...[
                          // const SizedBox(height: 4),
                          Text(
                            weather.description,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (weather != null)
                          Consumer<SettingsViewModel>(
                            builder: (context, settings, _) {
                              return SizedBox(
                                // allow the text to scale down if space is tight
                
                                child: FittedBox(
                    
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    settings.getTemperatureDisplay(
                                        weather.temperature),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                              width: 36),
                          iconSize: 20,
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Remove Favorite'),
                                content: Text(
                                  'Remove ${city.name} from favorites?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      viewModel.removeFavorite(city);
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Remove'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      // Load weather for selected city and go to home
                      context.read<WeatherViewModel>().loadWeatherByCoordinates(
                            city.lat,
                            city.lon,
                          );
                      Navigator.of(context).pop();
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
