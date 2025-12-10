import 'package:flutter/material.dart';

class WeatherDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> weatherData;

  const WeatherDetailsScreen({
    super.key,
    required this.weatherData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detailed Weather Information',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            _buildInfoCard(
              context,
              'Temperature Details',
              [
                _InfoItem('Current', '${weatherData['temperature']}°C'),
                _InfoItem('Feels Like', '${weatherData['feelsLike']}°C'),
                _InfoItem('Minimum', '${weatherData['tempMin']}°C'),
                _InfoItem('Maximum', '${weatherData['tempMax']}°C'),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              context,
              'Atmospheric Conditions',
              [
                _InfoItem('Pressure', '${weatherData['pressure']} hPa'),
                _InfoItem('Humidity', '${weatherData['humidity']}%'),
                _InfoItem('Visibility', '${weatherData['visibility']} m'),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              context,
              'Wind Information',
              [
                _InfoItem('Speed', '${weatherData['windSpeed']} m/s'),
                _InfoItem('Direction', '${weatherData['windDeg']}°'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    String title,
    List<_InfoItem> items,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.label,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        item.value,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;

  _InfoItem(this.label, this.value);
}
