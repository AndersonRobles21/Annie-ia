import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/wardrobe/domain/garment.dart';
import 'photo_store.dart';

Future<PhotoStore> openPlatformPhotoStore(String folder) async {
  // En Android es la carpeta privada de la app (`/data/data/<app>/app_flutter`):
  // no requiere permisos, no aparece en la galería y Android no la vacía
  // (a diferencia de la caché). Se borra al desinstalar la app.
  final documents = await getApplicationDocumentsDirectory();
  return FilePhotoStore(Directory(p.join(documents.path, folder)));
}

/// Fotos como archivos (WebP o JPEG) en una carpeta privada de la app.
class FilePhotoStore implements PhotoStore {
  FilePhotoStore(this.root);

  final Directory root;

  File _file(String relativePath) =>
      File(p.joinAll([root.path, ...p.posix.split(relativePath)]));

  @override
  Future<GarmentPhoto> save(String garmentId, CapturedPhoto photo) async {
    final display = p.posix.join(
      garmentId,
      photoFileName(
        'display',
        extension: PhotoFormat.of(photo.display).extension,
      ),
    );
    final thumb = p.posix.join(
      garmentId,
      photoFileName('thumb', extension: PhotoFormat.of(photo.thumb).extension),
    );
    final cutoutBytes = photo.cutout;
    final cutout = cutoutBytes == null
        ? null
        : p.posix.join(garmentId, photoFileName('cutout', extension: 'png'));
    final written = <String>[];
    try {
      await _writeAtomically(display, photo.display);
      written.add(display);
      await _writeAtomically(thumb, photo.thumb);
      written.add(thumb);
      if (cutout != null) await _writeAtomically(cutout, cutoutBytes!);
    } catch (_) {
      for (final path in written) {
        await _deleteQuietly(path);
      }
      rethrow;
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

  /// Escribe en un temporal y lo renombra: un cierre a mitad de escritura
  /// nunca deja una imagen truncada con el nombre definitivo.
  Future<void> _writeAtomically(String relativePath, List<int> bytes) async {
    final file = _file(relativePath);
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(file.path);
  }

  @override
  Future<void> delete(GarmentPhoto photo) async {
    for (final path in photo.paths) {
      await _deleteQuietly(path);
    }
    await _removeEmptyDir(_file(photo.displayPath).parent);
  }

  Future<void> _deleteQuietly(String relativePath) async {
    try {
      await _file(relativePath).delete();
    } on FileSystemException {
      // Ya no existe: no hay nada que borrar.
    }
  }

  Future<void> _removeEmptyDir(Directory dir) async {
    try {
      if (await dir.exists() && await dir.list().isEmpty) await dir.delete();
    } on FileSystemException {
      // Otro archivo apareció o ya se borró: se deja como está.
    }
  }

  @override
  ImageProvider? imageFor(String relativePath) {
    // Sin `existsSync`: se llama en cada build de cada tarjeta y una lectura
    // síncrona del disco en el hilo de UI provoca tirones al desplazarse. Si
    // el archivo falta, el `errorBuilder` de la imagen muestra el dibujo.
    return FileImage(_file(relativePath));
  }

  @override
  Future<int> removeOrphans(Set<String> referencedPaths) async {
    if (!await root.exists()) return 0;
    var removed = 0;
    await for (final entity in root.list(recursive: true)) {
      if (entity is! File) continue;
      final relative = p.posix.joinAll(
        p.split(p.relative(entity.path, from: root.path)),
      );
      if (!referencedPaths.contains(relative)) {
        try {
          await entity.delete();
          removed++;
        } on FileSystemException {
          // Se ignora: se intentará en el próximo arranque.
        }
      }
    }
    await for (final entity in root.list()) {
      if (entity is Directory) await _removeEmptyDir(entity);
    }
    return removed;
  }
}
