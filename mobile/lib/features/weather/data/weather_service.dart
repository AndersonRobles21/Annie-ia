import 'dart:async';
import 'dart:convert';

import '../domain/weather.dart';
import 'http_get_io.dart' if (dart.library.js_interop) 'http_get_web.dart';

/// Pronóstico y búsqueda de ciudades.
abstract interface class WeatherService {
  Future<List<WeatherCity>> searchCities(String query);
  Future<DayForecast> todayForecast(WeatherCity city);
}

/// Open-Meteo (https://open-meteo.com): gratuito, sin clave ni registro.
/// Solo se envían el nombre buscado o las coordenadas de la ciudad elegida.
class OpenMeteoWeatherService implements WeatherService {
  const OpenMeteoWeatherService({
    this.get = httpGetString,
    this.timeout = const Duration(seconds: 12),
  });

  final Future<String> Function(Uri uri) get;
  final Duration timeout;

  @override
  Future<List<WeatherCity>> searchCities(String query) async {
    final name = query.trim();
    if (name.length < 2) return const [];
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'count': '8',
      'language': 'es',
      'format': 'json',
    });
    final json = await _getJson(uri);
    final results = json['results'];
    if (results is! List) return const [];
    return [
      for (final item in results.whereType<Map<String, Object?>>())
        if (item['latitude'] is num && item['longitude'] is num)
          WeatherCity(
            name: (item['name'] as String?) ?? name,
            region: (item['admin1'] as String?) ?? '',
            country: (item['country'] as String?) ?? '',
            latitude: (item['latitude']! as num).toDouble(),
            longitude: (item['longitude']! as num).toDouble(),
          ),
    ];
  }

  @override
  Future<DayForecast> todayForecast(WeatherCity city) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toStringAsFixed(4),
      'longitude': city.longitude.toStringAsFixed(4),
      'current': 'temperature_2m,weather_code',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '1',
    });
    final json = await _getJson(uri);
    final current = json['current'];
    final daily = json['daily'];
    if (current is! Map || daily is! Map) {
      throw const FormatException('Respuesta de pronóstico incompleta.');
    }
    num first(String key) {
      final values = daily[key];
      if (values is List && values.isNotEmpty && values.first is num) {
        return values.first as num;
      }
      throw FormatException('Falta "$key" en el pronóstico.');
    }

    final precipitation = daily['precipitation_probability_max'];
    return DayForecast(
      currentTemperature: (current['temperature_2m'] as num).toDouble(),
      maxTemperature: first('temperature_2m_max').toDouble(),
      minTemperature: first('temperature_2m_min').toDouble(),
      // Algunas zonas no tienen probabilidad de lluvia: se toma como 0.
      precipitationProbability:
          precipitation is List &&
              precipitation.isNotEmpty &&
              precipitation.first is num
          ? (precipitation.first as num).round()
          : 0,
      weatherCode: first('weather_code').toInt(),
    );
  }

  Future<Map<String, Object?>> _getJson(Uri uri) async {
    final body = await get(uri).timeout(timeout);
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Respuesta inesperada del servicio.');
    }
    return decoded;
  }
}
