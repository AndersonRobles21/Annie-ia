import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/annie_catalog.dart';
import '../../../core/network/annie_api.dart';
import '../../../core/network/http_response.dart';
import '../../../core/photos/photo_store.dart';

/// Atributos que la IA sugiere para una prenda. Todo es opcional: son
/// sugerencias que el usuario puede corregir.
class GarmentAnalysis {
  const GarmentAnalysis({
    this.name,
    this.category,
    this.type,
    this.colors = const [],
    this.seasons = const {},
    this.occasions = const {},
    this.qualityWarnings = const [],
  });

  /// Lee la respuesta de `POST /garments/analyze`. Es tolerante: ignora
  /// valores que esta versión de la app no conoce.
  factory GarmentAnalysis.fromJson(Map<String, Object?> json) {
    final type = _byName(GarmentType.values, json['type']);
    final name = json['name'];
    return GarmentAnalysis(
      name: name is String && name.trim().isNotEmpty ? name.trim() : null,
      // El tipo manda: así categoría y tipo siempre son coherentes.
      category:
          type?.category ?? _byName(GarmentCategory.values, json['category']),
      type: type,
      colors: _listByName(GarmentColor.values, json['colors']).take(3).toList(),
      seasons: _listByName(Season.values, json['seasons']).toSet(),
      occasions: _listByName(Occasion.values, json['occasions']).toSet(),
      qualityWarnings: [
        if (json['quality_warnings'] case final List<Object?> warnings)
          for (final w in warnings)
            if (w is String && w.trim().isNotEmpty) w.trim(),
      ],
    );
  }

  final String? name;
  final GarmentCategory? category;
  final GarmentType? type;
  final List<GarmentColor> colors;
  final Set<Season> seasons;
  final Set<Occasion> occasions;
  final List<String> qualityWarnings;

  /// `true` si no trae ningún atributo utilizable (p. ej., no había prenda).
  bool get isEmpty =>
      name == null &&
      category == null &&
      colors.isEmpty &&
      seasons.isEmpty &&
      occasions.isEmpty;

  static T? _byName<T extends Enum>(List<T> values, Object? raw) {
    if (raw is! String) return null;
    final key = raw.trim().toLowerCase();
    for (final value in values) {
      if (value.name == key) return value;
    }
    return null;
  }

  static List<T> _listByName<T extends Enum>(List<T> values, Object? raw) {
    if (raw is! List) return const [];
    final result = <T>[];
    for (final item in raw) {
      final value = _byName(values, item);
      if (value != null && !result.contains(value)) result.add(value);
    }
    return result;
  }
}

/// Fallo del análisis con un mensaje listo para mostrar al usuario.
class GarmentAnalysisException implements Exception {
  const GarmentAnalysisException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class GarmentAnalysisService {
  /// Analiza la foto (WebP, JPEG o PNG) de una prenda. Lanza
  /// [GarmentAnalysisException].
  Future<GarmentAnalysis> analyze(List<int> imageBytes);
}

/// Usa el backend de ANNIE (`POST /garments/analyze`); la clave del
/// proveedor de IA vive solo en el servidor.
class ApiGarmentAnalysisService implements GarmentAnalysisService {
  ApiGarmentAnalysisService(
    this._api, {
    // El servidor espera hasta 30 s a la IA; se deja margen para la red.
    this.timeout = const Duration(seconds: 40),
  });

  final AnnieApi _api;
  final Duration timeout;

  @override
  Future<GarmentAnalysis> analyze(List<int> imageBytes) async {
    final body = {
      'image_base64': base64Encode(imageBytes),
      'mime_type': PhotoFormat.of(imageBytes).mimeType,
    };
    final HttpTextResponse response;
    try {
      response = await _api.send(
        'POST',
        '/garments/analyze',
        json: body,
        timeout: timeout,
      );
    } on TimeoutException {
      throw const GarmentAnalysisException(
        'El análisis tardó demasiado. Inténtalo de nuevo.',
      );
    } catch (_) {
      throw const GarmentAnalysisException(
        'No hay conexión con el servidor de ANNIE.',
      );
    }
    switch (response.statusCode) {
      case 200:
        try {
          final json = jsonDecode(response.body);
          if (json is Map<String, Object?>) {
            return GarmentAnalysis.fromJson(json);
          }
        } on FormatException {
          // Se trata abajo como respuesta no válida.
        }
        throw const GarmentAnalysisException(
          'La respuesta del análisis no es válida.',
        );
      case 401:
        throw const GarmentAnalysisException(
          'Inicia sesión (en Perfil) para usar el análisis con IA.',
        );
      case 413 || 422:
        throw const GarmentAnalysisException(
          'No se pudo analizar esta foto. Prueba con otra.',
        );
      case 429:
        throw const GarmentAnalysisException(
          'Hiciste muchos análisis seguidos. Espera un minuto y vuelve a '
          'intentarlo.',
        );
      case 503:
        throw const GarmentAnalysisException(
          'El análisis con IA no está disponible ahora.',
        );
      case 504:
        throw const GarmentAnalysisException(
          'El análisis tardó demasiado. Inténtalo de nuevo.',
        );
      default:
        throw const GarmentAnalysisException(
          'El análisis falló. Inténtalo de nuevo.',
        );
    }
  }
}

/// Servicio de análisis; las pruebas lo reemplazan por uno falso.
final garmentAnalysisServiceProvider = Provider<GarmentAnalysisService>(
  (ref) => ApiGarmentAnalysisService(ref.watch(annieApiProvider)),
);
