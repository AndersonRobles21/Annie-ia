import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:annie_mobile/core/data/annie_catalog.dart';
import 'package:annie_mobile/core/data/annie_providers.dart';
import 'package:annie_mobile/core/data/in_memory_annie_repository.dart';
import 'package:annie_mobile/core/network/annie_api.dart';
import 'package:annie_mobile/core/network/http_response.dart';
import 'package:annie_mobile/core/photos/photo_store_memory.dart';
import 'package:annie_mobile/features/add_garment/data/garment_analysis_service.dart';
import 'package:annie_mobile/features/add_garment/presentation/add_garment_screen.dart';
import 'package:annie_mobile/features/add_garment/presentation/photo_guide.dart';
import 'package:annie_mobile/features/weather/data/weather_service.dart';
import 'package:annie_mobile/features/weather/domain/weather.dart';
import 'package:annie_mobile/features/weather/weather_providers.dart';

void main() {
  group('GarmentAnalysis.fromJson', () {
    test('lee valores conocidos e ignora los desconocidos', () {
      final analysis = GarmentAnalysis.fromJson({
        'name': ' Jean azul ',
        'category': 'tops', // Contradice al tipo: gana el tipo.
        'type': 'jeans',
        'colors': ['denim', 'neon', 'denim', 'white', 'black', 'gray'],
        'seasons': ['autumn', 'monsoon'],
        'occasions': ['casual'],
        'quality_warnings': ['Poca luz', '', 3],
      });
      expect(analysis.name, 'Jean azul');
      expect(analysis.type, GarmentType.jeans);
      expect(analysis.category, GarmentCategory.bottoms);
      expect(analysis.colors, [
        GarmentColor.denim,
        GarmentColor.white,
        GarmentColor.black,
      ]);
      expect(analysis.seasons, {Season.autumn});
      expect(analysis.occasions, {Occasion.casual});
      expect(analysis.qualityWarnings, ['Poca luz']);
      expect(analysis.isEmpty, isFalse);
    });

    test('sin prenda en la foto queda vacío', () {
      final analysis = GarmentAnalysis.fromJson({
        'name': null,
        'colors': [],
        'quality_warnings': ['No se ve ninguna prenda'],
      });
      expect(analysis.isEmpty, isTrue);
      expect(analysis.qualityWarnings, hasLength(1));
    });
  });

  group('ApiGarmentAnalysisService', () {
    ApiGarmentAnalysisService serviceReturning(
      int status,
      String body, {
      void Function(Uri uri, Map<String, Object?> json)? onRequest,
      String? token,
      void Function(Map<String, String> headers)? onHeaders,
    }) => ApiGarmentAnalysisService(
      AnnieApi(
        baseUrl: 'http://api.test/api/v1/',
        accessToken: () async => token,
        request: (method, uri, {headers = const {}, jsonBody}) async {
          expect(method, 'POST');
          onHeaders?.call(headers);
          onRequest?.call(uri, jsonDecode(jsonBody!) as Map<String, Object?>);
          return HttpTextResponse(status, body);
        },
      ),
    );

    test('envía el token de la sesión si la hay', () async {
      late Map<String, String> sent;
      await serviceReturning(
        200,
        '{}',
        token: 'abc',
        onHeaders: (headers) => sent = headers,
      ).analyze([1]);
      expect(sent['Authorization'], 'Bearer abc');

      await serviceReturning(
        200,
        '{}',
        onHeaders: (headers) => sent = headers,
      ).analyze([1]);
      expect(sent.containsKey('Authorization'), isFalse);
    });

    test('envía la foto en base64 y devuelve el análisis', () async {
      late Uri sentUri;
      late Map<String, Object?> sent;
      final service = serviceReturning(
        200,
        jsonEncode({
          'name': 'Camisa',
          'type': 'shirt',
          'colors': ['white'],
        }),
        onRequest: (uri, json) {
          sentUri = uri;
          sent = json;
        },
      );
      final analysis = await service.analyze([0xFF, 0xD8, 0xFF, 1, 2]);
      expect(sentUri.toString(), 'http://api.test/api/v1/garments/analyze');
      expect(sent['mime_type'], 'image/jpeg');
      expect(base64Decode(sent['image_base64']! as String), [
        0xFF,
        0xD8,
        0xFF,
        1,
        2,
      ]);
      expect(analysis.type, GarmentType.shirt);
    });

    test('declara image/webp cuando la foto es WebP', () async {
      late Map<String, Object?> sent;
      final service = serviceReturning(
        200,
        jsonEncode({'name': 'Camisa'}),
        onRequest: (_, json) => sent = json,
      );
      await service.analyze(webpBytes);
      expect(sent['mime_type'], 'image/webp');
    });

    for (final (status, message) in [
      (401, 'Inicia sesión'),
      (429, 'Espera un minuto'),
      (503, 'no está disponible'),
      (504, 'tardó demasiado'),
      (422, 'Prueba con otra'),
      (502, 'falló'),
    ]) {
      test('HTTP $status da un mensaje claro', () async {
        await expectLater(
          serviceReturning(status, '{"detail":"x"}').analyze([1]),
          throwsA(
            isA<GarmentAnalysisException>().having(
              (e) => e.message,
              'message',
              contains(message),
            ),
          ),
        );
      });
    }

    test('cuerpo inválido y fallos de red se convierten en mensajes', () async {
      await expectLater(
        serviceReturning(200, 'no es json').analyze([1]),
        throwsA(isA<GarmentAnalysisException>()),
      );
      final offline = ApiGarmentAnalysisService(
        AnnieApi(
          request: (method, uri, {headers = const {}, jsonBody}) async =>
              throw const SocketLikeError(),
        ),
      );
      await expectLater(
        offline.analyze([1]),
        throwsA(
          isA<GarmentAnalysisException>().having(
            (e) => e.message,
            'message',
            contains('conexión'),
          ),
        ),
      );
    });
  });

  group('pantalla de agregar prenda', () {
    const channel = MethodChannel('annie/photo_capture');
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (call) async => {
              'display': jpeg,
              'thumb': jpeg,
              'width': 10,
              'height': 10,
            },
          );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    Future<void> pumpScreen(
      WidgetTester tester,
      GarmentAnalysisService service, {
      bool guideSeen = true,
    }) async {
      final repository = InMemoryAnnieRepository();
      if (guideSeen) {
        await repository.setSetting(photoGuideSeenSettingKey, 'visto');
      }
      tester.view
        ..physicalSize = const Size(800, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            annieRepositoryProvider.overrideWithValue(repository),
            photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
            weatherServiceProvider.overrideWithValue(_NoWeather()),
            garmentAnalysisServiceProvider.overrideWithValue(service),
          ],
          child: const MaterialApp(home: AddGarmentScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('al elegir una foto rellena el formulario', (tester) async {
      final pending = Completer<GarmentAnalysis>();
      await pumpScreen(tester, _FakeAnalysis((_) => pending.future));

      await tester.tap(find.text('Galería'));
      await tester.pump();
      expect(find.textContaining('Analizando la prenda'), findsOneWidget);

      pending.complete(
        const GarmentAnalysis(
          name: 'Blazer negro',
          category: GarmentCategory.outerwear,
          type: GarmentType.blazer,
          colors: [GarmentColor.black],
          seasons: {Season.autumn, Season.winter},
          occasions: {Occasion.work},
          qualityWarnings: ['La prenda sale cortada'],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Blazer negro'), findsOneWidget);
      expect(find.text('Blazer'), findsOneWidget);
      expect(find.text('Abrigos y chaquetas'), findsOneWidget);
      expect(find.textContaining('Completamos los datos'), findsOneWidget);
      expect(find.text('La prenda sale cortada'), findsOneWidget);
    });

    testWidgets('respeta el nombre escrito por el usuario', (tester) async {
      await pumpScreen(
        tester,
        _FakeAnalysis(
          (_) async => const GarmentAnalysis(
            name: 'Camisa blanca',
            type: GarmentType.shirt,
            category: GarmentCategory.tops,
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'Mi favorita');
      await tester.tap(find.text('Galería'));
      await tester.pumpAndSettle();

      expect(find.text('Mi favorita'), findsOneWidget);
      expect(find.text('Camisa blanca'), findsNothing);
      expect(find.text('Camisa'), findsOneWidget);
    });

    testWidgets('la guía de fotos aparece solo la primera vez', (tester) async {
      await pumpScreen(
        tester,
        _FakeAnalysis((_) async => const GarmentAnalysis()),
        guideSeen: false,
      );

      await tester.tap(find.text('Galería'));
      await tester.pumpAndSettle();
      expect(find.text('Cómo fotografiar tus prendas'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Siguiente'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      expect(find.text('Cómo fotografiar tus prendas'), findsNothing);

      await tester.tap(find.text('Galería'));
      await tester.pumpAndSettle();
      expect(find.text('Cómo fotografiar tus prendas'), findsNothing);

      // Sigue disponible a demanda.
      await tester.tap(find.text('¿Cómo tomar la foto?'));
      await tester.pumpAndSettle();
      expect(find.text('Cómo fotografiar tus prendas'), findsOneWidget);
    });

    testWidgets('si falla, avisa y permite reintentar', (tester) async {
      var calls = 0;
      await pumpScreen(
        tester,
        _FakeAnalysis((_) async {
          calls++;
          if (calls == 1) {
            throw const GarmentAnalysisException(
              'El análisis con IA no está disponible ahora.',
            );
          }
          return const GarmentAnalysis(
            name: 'Bufanda',
            type: GarmentType.scarf,
          );
        }),
      );
      await tester.tap(find.text('Galería'));
      await tester.pumpAndSettle();
      expect(
        find.text('El análisis con IA no está disponible ahora.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reintentar análisis'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('Bufanda'), findsWidgets);
    });
  });
}

class SocketLikeError implements Exception {
  const SocketLikeError();
}

class _FakeAnalysis implements GarmentAnalysisService {
  _FakeAnalysis(this.onAnalyze);

  final Future<GarmentAnalysis> Function(List<int> bytes) onAnalyze;

  @override
  Future<GarmentAnalysis> analyze(List<int> jpegBytes) => onAnalyze(jpegBytes);
}

class _NoWeather implements WeatherService {
  @override
  Future<List<WeatherCity>> searchCities(String query) async => const [];

  @override
  Future<DayForecast> todayForecast(WeatherCity city) =>
      throw UnimplementedError();
}

/// Cabecera mínima de un WebP: "RIFF" + tamaño + "WEBP" + "VP8 ".
const webpBytes = [
  0x52, 0x49, 0x46, 0x46, 4, 0, 0, 0, //
  0x57, 0x45, 0x42, 0x50, 0x56, 0x50, 0x38, 0x20,
];
