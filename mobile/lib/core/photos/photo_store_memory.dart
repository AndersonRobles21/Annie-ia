import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../features/wardrobe/domain/garment.dart';
import 'photo_store.dart';

Future<PhotoStore> openPlatformPhotoStore(String folder) async =>
    MemoryPhotoStore();

/// Fotos en memoria: se usa en web (sin sistema de archivos) y en pruebas.
/// En web las fotos se pierden al recargar la página.
class MemoryPhotoStore implements PhotoStore {
  final Map<String, Uint8List> files = {};

  @override
  Future<GarmentPhoto> save(String garmentId, CapturedPhoto photo) async {
    final display =
        '$garmentId/${photoFileName('display', extension: PhotoFormat.of(photo.display).extension)}';
    final thumb =
        '$garmentId/${photoFileName('thumb', extension: PhotoFormat.of(photo.thumb).extension)}';
    files[display] = Uint8List.fromList(photo.display);
    files[thumb] = Uint8List.fromList(photo.thumb);
    final cutoutBytes = photo.cutout;
    String? cutout;
    if (cutoutBytes != null) {
      cutout = '$garmentId/${photoFileName('cutout', extension: 'png')}';
      files[cutout] = Uint8List.fromList(cutoutBytes);
    }
    return GarmentPhoto(
      displayPath: display,
      thumbPath: thumb,
      width: photo.width,
      height: photo.height,
      displaySizeBytes: photo.display.length,
      thumbSizeBytes: photo.thumb.length,
      cutoutPath: cutout,
      cutoutSizeBytes: cutoutBytes?.length ?? 0,
    );
  }

  @override
  Future<void> delete(GarmentPhoto photo) async {
    for (final path in photo.paths) {
      files.remove(path);
    }
  }

  @override
  ImageProvider? imageFor(String relativePath) {
    final bytes = files[relativePath];
    return bytes == null ? null : MemoryImage(bytes);
  }

  @override
  Future<int> removeOrphans(Set<String> referencedPaths) async {
    final orphans = files.keys.where((p) => !referencedPaths.contains(p));
    final list = orphans.toList();
    list.forEach(files.remove);
    return list.length;
  }
}
