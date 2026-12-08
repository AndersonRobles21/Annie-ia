import 'package:flutter/material.dart';

import '../../../core/data/annie_catalog.dart';

/// Clima simplificado que usa ANNIE para sugerir outfits.
enum WeatherKind {
  hot('Calor', Icons.wb_sunny_outlined, {Season.summer, Season.spring}),
  mild('Templado', Icons.cloud_outlined, {Season.spring, Season.autumn}),
  rain('Lluvia', Icons.water_drop_outlined, {Season.autumn, Season.winter}),
  cold('Frío', Icons.ac_unit, {Season.winter, Season.autumn});

  const WeatherKind(this.label, this.icon, this.seasons);

  final String label;
  final IconData icon;

  /// Temporadas de prenda que encajan con este clima.
  final Set<Season> seasons;
}

/// Ciudad elegida por el usuario para consultar el pronóstico.
class WeatherCity {
  const WeatherCity({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region = '',
    this.country = '',
  });

  factory WeatherCity.fromJson(Map<String, Object?> json) => WeatherCity(
    name: json['name']! as String,
    latitude: (json['latitude']! as num).toDouble(),
    longitude: (json['longitude']! as num).toDouble(),
    region: (json['region'] as String?) ?? '',
    country: (json['country'] as String?) ?? '',
  );

  final String name;
  final String region;
  final String country;
  final double latitude;
  final double longitude;

  /// "Medellín, Antioquia, Colombia".
  String get fullName =>
      [name, region, country].where((part) => part.isNotEmpty).join(', ');

  Map<String, Object?> toJson() => {
    'name': name,
    'region': region,
    'country': country,
    'latitude': latitude,
    'longitude': longitude,
  };
}

/// Pronóstico del día.
class DayForecast {
  const DayForecast({
    required this.currentTemperature,
    required this.maxTemperature,
    required this.minTemperature,
    required this.precipitationProbability,
    required this.weatherCode,
  });

  final double currentTemperature;
  final double maxTemperature;
  final double minTemperature;

  /// Probabilidad máxima de lluvia del día (0–100).
  final int precipitationProbability;

  /// Código WMO del día.
  final int weatherCode;

  WeatherKind get kind => classifyWeather(
    maxTemperature: maxTemperature,
    precipitationProbability: precipitationProbability,
    weatherCode: weatherCode,
  );
}

// Códigos WMO: llovizna, lluvia, chubascos y tormentas.
const _rainCodes = {
  51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82, 95, 96, 99, //
};
// Nieve.
const _snowCodes = {71, 73, 75, 77, 85, 86};

/// Reduce el pronóstico a una de las categorías que entiende ANNIE.
WeatherKind classifyWeather({
  required double maxTemperature,
  required int precipitationProbability,
  required int weatherCode,
}) {
  if (_snowCodes.contains(weatherCode)) return WeatherKind.cold;
  if (precipitationProbability >= 50 || _rainCodes.contains(weatherCode)) {
    return WeatherKind.rain;
  }
  if (maxTemperature >= 26) return WeatherKind.hot;
  if (maxTemperature <= 14) return WeatherKind.cold;
  return WeatherKind.mild;
}
