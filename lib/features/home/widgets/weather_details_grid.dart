import 'package:flutter/material.dart';
import '../../../core/models/weather.dart';
import '../../settings/viewmodels/settings_viewmodel.dart';

class WeatherDetailsGrid extends StatelessWidget {
  final Weather weather;
  final SettingsViewModel settings;

  const WeatherDetailsGrid({
    super.key,
    required this.weather,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weather Details',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: [
            _buildDetailCard(
              context,
              'Humidity',
              '${weather.humidity}%',
              Icons.water_drop,
              Colors.blue,
            ),
            _buildDetailCard(
              context,
              'Wind Speed',
              '${weather.windSpeed} m/s',
              Icons.air,
              Colors.teal,
            ),
            _buildDetailCard(
              context,
              'Pressure',
              '${weather.pressure} hPa',
              Icons.compress,
              Colors.orange,
            ),
            _buildDetailCard(
              context,
              'Visibility',
              '${(weather.visibility / 1000).toStringAsFixed(1)} km',
              Icons.visibility,
              Colors.purple,
            ),
            _buildDetailCard(
              context,
              'Cloudiness',
              '${weather.clouds}%',
              Icons.cloud,
              Colors.grey,
            ),
            _buildDetailCard(
              context,
              'Wind Direction',
              '${weather.windDeg}°',
              Icons.navigation,
              Colors.indigo,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
