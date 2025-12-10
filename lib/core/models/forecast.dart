import 'package:equatable/equatable.dart';

class ForecastItem extends Equatable {
  final DateTime dateTime;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;
  final String description;
  final String main;
  final String icon;
  final double windSpeed;
  final int windDeg;
  final int clouds;
  final double? rain3h;
  final double? snow3h;
  final double pop; // Probability of precipitation

  const ForecastItem({
    required this.dateTime,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
    required this.description,
    required this.main,
    required this.icon,
    required this.windSpeed,
    required this.windDeg,
    required this.clouds,
    this.rain3h,
    this.snow3h,
    required this.pop,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    return ForecastItem(
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      pressure: json['main']['pressure'] as int,
      humidity: json['main']['humidity'] as int,
      description: json['weather'][0]['description'] ?? '',
      main: json['weather'][0]['main'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      windDeg: json['wind']['deg'] as int,
      clouds: json['clouds']['all'] as int,
      rain3h: json['rain']?['3h']?.toDouble(),
      snow3h: json['snow']?['3h']?.toDouble(),
      pop: (json['pop'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [dateTime, temperature, main];
}

class Forecast extends Equatable {
  final String cityName;
  final String country;
  final double lat;
  final double lon;
  final List<ForecastItem> items;

  const Forecast({
    required this.cityName,
    required this.country,
    required this.lat,
    required this.lon,
    required this.items,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final list = json['list'] as List;
    final items = list.map((item) => ForecastItem.fromJson(item)).toList();

    return Forecast(
      cityName: json['city']['name'] ?? '',
      country: json['city']['country'] ?? '',
      lat: (json['city']['coord']['lat'] as num).toDouble(),
      lon: (json['city']['coord']['lon'] as num).toDouble(),
      items: items,
    );
  }

  @override
  List<Object?> get props => [cityName, lat, lon, items];
}
