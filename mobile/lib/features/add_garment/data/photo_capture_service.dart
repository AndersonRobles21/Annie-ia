import 'dart:typed_data';

import 'package:flutter/services.dart';

class PhotoCaptureService {
  static const _channel = MethodChannel('annie/photo_capture');

  Future<Uint8List?> pickFromGallery() =>
      _channel.invokeMethod<Uint8List>('pickFromGallery');

  Future<Uint8List?> captureWithCamera() =>
      _channel.invokeMethod<Uint8List>('captureWithCamera');
}
