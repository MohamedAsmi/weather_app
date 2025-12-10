import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/settings_viewmodel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsViewModel>(
        builder: (context, viewModel, _) {
          return ListView(
            children: [
              const SizedBox(height: 16),
              _buildSectionHeader(context, 'Appearance'),
              _buildThemeSelector(context, viewModel),
              const Divider(),
              const SizedBox(height: 16),
              _buildSectionHeader(context, 'Units'),
              _buildTemperatureUnitSelector(context, viewModel),
              const Divider(),
              const SizedBox(height: 16),
              _buildSectionHeader(context, 'Notifications'),
              _buildNotificationSwitch(context, viewModel),
              const Divider(),
              const SizedBox(height: 16),
              _buildSectionHeader(context, 'About'),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Version'),
                subtitle: const Text('1.0.0'),
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('About Weather Mate'),
                subtitle: const Text('Tap to learn more'),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Weather Mate',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(Icons.wb_sunny, size: 48),
                    children: [
                      const Text(
                        'A comprehensive weather application with OpenWeatherMap API integration.',
                      ),
                      const SizedBox(height: 16),
                      const Text('Features:'),
                      const Text('• Real-time weather data'),
                      const Text('• 5-day forecast'),
                      const Text('• Favorite cities'),
                      const Text('• Location-based search'),
                      const Text('• Beautiful UI/UX'),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildThemeSelector(
      BuildContext context, SettingsViewModel viewModel) {
    return Column(
      children: [
        RadioListTile<ThemeMode>(
          title: const Text('Light'),
          subtitle: const Text('Light theme'),
          secondary: const Icon(Icons.light_mode),
          value: ThemeMode.light,
          groupValue: viewModel.themeMode,
          onChanged: (value) {
            if (value != null) {
              viewModel.setThemeMode(value);
            }
          },
        ),
        RadioListTile<ThemeMode>(
          title: const Text('Dark'),
          subtitle: const Text('Dark theme'),
          secondary: const Icon(Icons.dark_mode),
          value: ThemeMode.dark,
          groupValue: viewModel.themeMode,
          onChanged: (value) {
            if (value != null) {
              viewModel.setThemeMode(value);
            }
          },
        ),
        RadioListTile<ThemeMode>(
          title: const Text('System'),
          subtitle: const Text('Follow system theme'),
          secondary: const Icon(Icons.settings_suggest),
          value: ThemeMode.system,
          groupValue: viewModel.themeMode,
          onChanged: (value) {
            if (value != null) {
              viewModel.setThemeMode(value);
            }
          },
        ),
      ],
    );
  }

  Widget _buildTemperatureUnitSelector(
    BuildContext context,
    SettingsViewModel viewModel,
  ) {
    return Column(
      children: [
        RadioListTile<String>(
          title: const Text('Celsius (°C)'),
          subtitle: const Text('Metric system'),
          secondary: const Icon(Icons.thermostat),
          value: 'celsius',
          groupValue: viewModel.temperatureUnit,
          onChanged: (value) {
            if (value != null) {
              viewModel.setTemperatureUnit(value);
            }
          },
        ),
        RadioListTile<String>(
          title: const Text('Fahrenheit (°F)'),
          subtitle: const Text('Imperial system'),
          secondary: const Icon(Icons.thermostat),
          value: 'fahrenheit',
          groupValue: viewModel.temperatureUnit,
          onChanged: (value) {
            if (value != null) {
              viewModel.setTemperatureUnit(value);
            }
          },
        ),
        RadioListTile<String>(
          title: const Text('Kelvin (K)'),
          subtitle: const Text('Scientific unit'),
          secondary: const Icon(Icons.thermostat),
          value: 'kelvin',
          groupValue: viewModel.temperatureUnit,
          onChanged: (value) {
            if (value != null) {
              viewModel.setTemperatureUnit(value);
            }
          },
        ),
      ],
    );
  }

  Widget _buildNotificationSwitch(
    BuildContext context,
    SettingsViewModel viewModel,
  ) {
    return SwitchListTile(
      title: const Text('Weather Alerts'),
      subtitle: const Text('Receive weather notifications'),
      secondary: const Icon(Icons.notifications),
      value: viewModel.notificationsEnabled,
      onChanged: (value) {
        viewModel.setNotificationsEnabled(value);
      },
    );
  }
}
