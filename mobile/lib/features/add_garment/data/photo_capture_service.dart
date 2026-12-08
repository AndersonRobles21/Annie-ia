import 'package:flutter/services.dart';

import '../../../core/photos/photo_store.dart';

/// Cámara y galería mediante el canal nativo `annie/photo_capture`
/// (implementado en `MainActivity.kt`).
///
/// Android corrige la orientación y comprime la foto en dos variantes antes
/// de enviarla, de modo que la foto original de la cámara (3–12 MB) nunca
/// llega completa a la memoria de Dart.
class PhotoCaptureService {
  static const _channel = MethodChannel('annie/photo_capture');

  Future<CapturedPhoto?> pickFromGallery() => _invoke('pickFromGallery');

  Future<CapturedPhoto?> captureWithCamera() => _invoke('captureWithCamera');

  Future<CapturedPhoto?> _invoke(String method) async {
    final result = await _channel.invokeMapMethod<String, Object?>(method);
    if (result == null) return null; // El usuario canceló.
    final display = result['display'];
    final thumb = result['thumb'];
    final width = result['width'];
    final height = result['height'];
    if (display is! Uint8List ||
        thumb is! Uint8List ||
        width is! int ||
        height is! int) {
      throw PlatformException(
        code: 'invalid_photo',
        message: 'La fotografía recibida no es válida.',
      );
    }
    return CapturedPhoto(
      display: display,
      thumb: thumb,
      width: width,
      height: height,
    );
  }
}
