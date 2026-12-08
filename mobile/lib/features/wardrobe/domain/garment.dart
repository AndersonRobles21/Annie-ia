import '../../../core/data/annie_catalog.dart';

/// Fotografía de una prenda guardada en el dispositivo.
///
/// Las rutas son relativas a la carpeta privada de fotos de la app (ver
/// `PhotoStore`); nunca se guardan rutas absolutas ni bytes en la base.
class GarmentPhoto {
  const GarmentPhoto({
    required this.displayPath,
    required this.thumbPath,
    required this.width,
    required this.height,
    this.displaySizeBytes = 0,
    this.thumbSizeBytes = 0,
    this.cutoutPath,
    this.cutoutSizeBytes = 0,
  });

  /// Variante de detalle (lado largo ≈1280 px; ≈1600 px en fotos antiguas).
  final String displayPath;

  /// Variante para cuadrículas y listas (lado largo ≈400 px).
  final String thumbPath;

  /// Dimensiones de la variante `display`.
  final int width;
  final int height;
  final int displaySizeBytes;
  final int thumbSizeBytes;

  /// PNG con el fondo recortado para el maniquí; `null` si la foto no tenía
  /// un fondo liso que se pudiera quitar.
  final String? cutoutPath;
  final int cutoutSizeBytes;

  /// Todas las rutas de archivo de esta foto.
  List<String> get paths => {displayPath, thumbPath, ?cutoutPath}.toList();
}

class Garment {
  const Garment({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    required this.colors,
    required this.seasons,
    required this.occasions,
    required this.createdAt,
    this.favorite = false,
    this.notes = '',
    this.status = GarmentStatus.available,
    this.photo,
    this.isDemo = false,
  });

  final String id;
  final String name;
  final GarmentCategory category;
  final GarmentType type;
  final List<GarmentColor> colors;
  final Set<Season> seasons;
  final Set<Occasion> occasions;
  final DateTime createdAt;
  final bool favorite;
  final String notes;
  final GarmentStatus status;
  final GarmentPhoto? photo;
  final bool isDemo;

  bool get isAvailable => status == GarmentStatus.available;

  Garment copyWith({
    String? id,
    String? name,
    GarmentCategory? category,
    GarmentType? type,
    List<GarmentColor>? colors,
    Set<Season>? seasons,
    Set<Occasion>? occasions,
    DateTime? createdAt,
    bool? favorite,
    String? notes,
    GarmentStatus? status,
    GarmentPhoto? photo,
    bool clearPhoto = false,
    bool? isDemo,
  }) {
    return Garment(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      type: type ?? this.type,
      colors: colors ?? this.colors,
      seasons: seasons ?? this.seasons,
      occasions: occasions ?? this.occasions,
      createdAt: createdAt ?? this.createdAt,
      favorite: favorite ?? this.favorite,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      photo: clearPhoto ? null : photo ?? this.photo,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
