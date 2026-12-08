import 'package:annie_mobile/features/weather/data/weather_service.dart';
import 'package:annie_mobile/features/weather/domain/weather.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('classifyWeather', () {
    WeatherKind classify(double max, int rain, int code) => classifyWeather(
      maxTemperature: max,
      precipitationProbability: rain,
      weatherCode: code,
    );

    test('lluvia por probabilidad o por código', () {
      expect(classify(20, 60, 2), WeatherKind.rain);
      expect(classify(20, 10, 63), WeatherKind.rain);
      expect(classify(30, 0, 95), WeatherKind.rain);
    });

    test('temperatura decide calor, templado o frío', () {
      expect(classify(30, 0, 0), WeatherKind.hot);
      expect(classify(19, 20, 3), WeatherKind.mild);
      expect(classify(12, 0, 2), WeatherKind.cold);
    });

    test('la nieve es frío', () {
      expect(classify(2, 80, 73), WeatherKind.cold);
    });
  });

  group('OpenMeteoWeatherService', () {
    test('interpreta la búsqueda de ciudades', () async {
      Uri? requested;
      final service = OpenMeteoWeatherService(
        get: (uri) async {
          requested = uri;
          return '{"results":[{"name":"Madrid","latitude":40.4165,'
              '"longitude":-3.70256,"admin1":"Madrid","country":"España"},'
              '{"name":"Sin coordenadas"}]}';
        },
      );
      final cities = await service.searchCities(' Madrid ');
      expect(requested?.queryParameters['name'], 'Madrid');
      expect(requested?.queryParameters['language'], 'es');
      expect(cities, hasLength(1));
      expect(cities.single.fullName, 'Madrid, Madrid, España');
      expect(cities.single.latitude, closeTo(40.4165, 1e-6));
    });

    test('sin resultados devuelve una lista vacía', () async {
      final service = OpenMeteoWeatherService(get: (_) async => '{}');
      expect(await service.searchCities('xyz'), isEmpty);
      expect(await service.searchCities('a'), isEmpty);
    });

    test('interpreta el pronóstico del día', () async {
      final service = OpenMeteoWeatherService(
        get: (_) async =>
            '{"current":{"temperature_2m":12.4,"weather_code":2},'
            '"daily":{"weather_code":[61],"temperature_2m_max":[14.6],'
            '"temperature_2m_min":[5.3],"precipitation_probability_max":[70]}}',
      );
      final today = await service.todayForecast(
        const WeatherCity(name: 'X', latitude: 1, longitude: 2),
      );
      expect(today.currentTemperature, 12.4);
      expect(today.maxTemperature, 14.6);
      expect(today.precipitationProbability, 70);
      expect(today.kind, WeatherKind.rain);
    });

    test('un pronóstico incompleto es un error', () async {
      final service = OpenMeteoWeatherService(
        get: (_) async => '{"current":{"temperature_2m":1}}',
      );
      expect(
        () => service.todayForecast(
          const WeatherCity(name: 'X', latitude: 1, longitude: 2),
        ),
        throwsFormatException,
      );
    });
  });

  test('la ciudad se guarda y se lee en JSON', () {
    const city = WeatherCity(
      name: 'Cali',
      region: 'Valle del Cauca',
      country: 'Colombia',
      latitude: 3.43,
      longitude: -76.52,
    );
    final copy = WeatherCity.fromJson(city.toJson());
    expect(copy.fullName, city.fullName);
    expect(copy.longitude, city.longitude);
  });
}
