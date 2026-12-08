import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'background_mask.dart';

/// Recorta el fondo liso de la foto de una prenda y devuelve un PNG con
/// transparencia, listo para el maniquí. `null` si el fondo no es liso.
///
/// Todo ocurre en el dispositivo: no se envía la foto a ningún servicio.
Future<Uint8List?> removePlainBackground(
  Uint8List encoded, {
  int maxSide = 800,
}) async {
  // Decodificar reducido (la máscara no necesita la resolución completa).
  final buffer = await ui.ImmutableBuffer.fromUint8List(encoded);
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  final scale = math.min(
    1.0,
    maxSide / math.max(descriptor.width, descriptor.height),
  );
  final codec = await descriptor.instantiateCodec(
    targetWidth: math.max(1, (descriptor.width * scale).round()),
    targetHeight: math.max(1, (descriptor.height * scale).round()),
  );
  final frame = await codec.getNextFrame();
  final image = frame.image;
  final width = image.width;
  final height = image.height;
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  if (data == null) return null;
  final rgba = data.buffer.asUint8List();

  // El cálculo de la máscara es intensivo: va en otro isolate.
  final mask = await compute(
    computeBackgroundMask,
    MaskInput(rgba, width, height),
  );
  if (mask == null) return null;

  // Recorte al recuadro de la prenda con alfa binario (sin bordes
  // semitransparentes, que dependerían de si el motor premultiplica).
  final cw = mask.width, ch = mask.height;
  final out = Uint8List(cw * ch * 4);
  for (var y = 0; y < ch; y++) {
    for (var x = 0; x < cw; x++) {
      final src = (mask.top + y) * width + (mask.left + x);
      final dst = (y * cw + x) * 4;
      if (mask.alpha[src] == 0) continue;
      out[dst] = rgba[src * 4];
      out[dst + 1] = rgba[src * 4 + 1];
      out[dst + 2] = rgba[src * 4 + 2];
      out[dst + 3] = 255;
    }
  }

  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    out,
    cw,
    ch,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  final cutout = await completer.future;
  final png = await cutout.toByteData(format: ui.ImageByteFormat.png);
  cutout.dispose();
  return png?.buffer.asUint8List();
}
