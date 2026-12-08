import 'package:flutter/widgets.dart';

import '../../features/wardrobe/domain/garment.dart';
import '../data/ids.dart';
import 'photo_store_memory.dart'
    if (dart.library.io) 'photo_store_io.dart'
    as platform;

/// Foto ya comprimida en el dispositivo, todavía sin guardar.
class CapturedPhoto {
  const CapturedPhoto({
    required this.display,
    required this.thumb,
    required this.width,
    required this.height,
    this.cutout,
  });

  /// PNG sin fondo para el maniquí (opcional).
  final List<int>? cutout;

  CapturedPhoto withCutout(List<int>? cutout) => CapturedPhoto(
    display: display,
    thumb: thumb,
    width: width,
    height: height,
    cutout: cutout,
  );

  /// Imagen de detalle (lado largo ≈1280 px): WebP en Android 11+, JPEG en
  /// versiones anteriores.
  final List<int> display;

  /// Imagen de miniatura (lado largo ≈400 px), mismo formato que [display].
  final List<int> thumb;

  /// Dimensiones de `display`.
  final int width;
  final int height;
}

/// Guarda las fotos de las prendas fuera de la base de datos.
///
/// Las rutas que devuelve son relativas (`{garment_id}/{variante}-{token}.webp`,
/// o `.jpg` en fotos antiguas o de Android 10 o anterior)
/// para que sigan siendo válidas si cambia la ubicación absoluta de la app y
/// para reutilizar la misma forma de clave en Supabase Storage.
abstract class PhotoStore {
  /// Abre el almacenamiento de la plataforma: archivos privados en Android y
  /// escritorio, memoria en web. Cada cuenta usa su propia [folder].
  static Future<PhotoStore> open({String folder = 'photos'}) =>
      platform.openPlatformPhotoStore(folder);

  /// Escribe las variantes de la foto. Cada guardado usa nombres nuevos, de
  /// modo que reemplazar una foto nunca sobrescribe la anterior antes de que
  /// la base de datos confirme el cambio.
  Future<GarmentPhoto> save(String garmentId, CapturedPhoto photo);

  /// Borra los archivos de una foto. No falla si ya no existen.
  Future<void> delete(GarmentPhoto photo);

  /// Imagen para mostrar una ruta relativa. Debe ser barata (se llama en cada
  /// build): no comprueba el disco, así que un archivo ausente se detecta al
  /// cargar la imagen. Puede devolver `null` si ya se sabe que no existe.
  ImageProvider? imageFor(String relativePath);

  /// Borra archivos que la base de datos no referencia (por ejemplo, tras un
  /// cierre inesperado entre escribir la foto y guardar la prenda).
  Future<int> removeOrphans(Set<String> referencedPaths);
}

/// Nombre de archivo único para una variante.
String photoFileName(String variant, {String extension = 'jpg'}) =>
    '$variant-${newId().substring(0, 8)}.$extension';

/// Formato de una imagen comprimida, reconocido por sus primeros bytes.
enum PhotoFormat {
  jpeg('jpg', 'image/jpeg'),
  webp('webp', 'image/webp'),
  png('png', 'image/png');

  const PhotoFormat(this.extension, this.mimeType);

  final String extension;
  final String mimeType;

  /// Si la firma no se reconoce se asume JPEG, el formato histórico.
  static PhotoFormat of(List<int> bytes) {
    bool startsWith(List<int> signature, [int offset = 0]) {
      if (bytes.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (bytes[offset + i] != signature[i]) return false;
      }
      return true;
    }

    // WebP: "RIFF" + tamaño (4 bytes) + "WEBP".
    if (startsWith(const [0x52, 0x49, 0x46, 0x46]) &&
        startsWith(const [0x57, 0x45, 0x42, 0x50], 8)) {
      return PhotoFormat.webp;
    }
    if (startsWith(const [0x89, 0x50, 0x4E, 0x47])) return PhotoFormat.png;
    return PhotoFormat.jpeg;
  }
}
