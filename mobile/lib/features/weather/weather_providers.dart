import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/annie_providers.dart';
import 'data/weather_service.dart';
import 'domain/weather.dart';

const weatherCitySettingKey = 'weather_city';

/// Servicio de clima; las pruebas lo reemplazan por uno falso.
final weatherServiceProvider = Provider<WeatherService>(
  (ref) => const OpenMeteoWeatherService(),
);

/// Ciudad guardada para el clima (`null` si no se ha configurado).
final weatherCityProvider =
    AsyncNotifierProvider<WeatherCityController, WeatherCity?>(
      WeatherCityController.new,
    );

class WeatherCityController extends AsyncNotifier<WeatherCity?> {
  @override
  Future<WeatherCity?> build() async {
    final raw = await ref
        .watch(annieRepositoryProvider)
        .getSetting(weatherCitySettingKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return WeatherCity.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return null; // Valor corrupto: se trata como no configurado.
    }
  }

  Future<void> setCity(WeatherCity? city) async {
    await ref
        .read(annieRepositoryProvider)
        .setSetting(
          weatherCitySettingKey,
          city == null ? '' : jsonEncode(city.toJson()),
        );
    state = AsyncData(city);
  }
}

/// Pronóstico de hoy para la ciudad guardada; `null` sin ciudad.
final todayForecastProvider = FutureProvider<DayForecast?>((ref) async {
  final city = await ref.watch(weatherCityProvider.future);
  if (city == null) return null;
  return ref.watch(weatherServiceProvider).todayForecast(city);
});
