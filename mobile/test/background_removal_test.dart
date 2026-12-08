import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:annie_mobile/core/photos/background_mask.dart';
import 'package:annie_mobile/core/photos/background_remover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Imagen RGBA sintética: fondo de un color y rectángulos encima.
MaskInput image(
  int w,
  int h, {
  required List<int> background,
  List<(Rect, List<int>)> shapes = const [],
  int noise = 0,
  int seed = 1,
}) {
  final random = math.Random(seed);
  final px = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var color = background;
      for (final (rect, c) in shapes) {
        if (rect.contains(Offset(x + 0.5, y + 0.5))) color = c;
      }
      final i = (y * w + x) * 4;
      for (var k = 0; k < 3; k++) {
        final jitter = noise == 0 ? 0 : random.nextInt(noise * 2 + 1) - noise;
        px[i + k] = (color[k] + jitter).clamp(0, 255);
      }
      px[i + 3] = 255;
    }
  }
  return MaskInput(px, w, h);
}

void main() {
  const white = [245, 245, 242];
  const red = [180, 30, 40];

  test('separa una prenda de un fondo liso', () {
    final mask = computeBackgroundMask(
      image(
        100,
        120,
        background: white,
        shapes: [(const Rect.fromLTRB(30, 20, 70, 100), red)],
      ),
    )!;

    expect(mask.alpha[50 * 100 + 50], 255); // Centro de la prenda.
    expect(mask.alpha[5 * 100 + 5], 0); // Esquina de fondo.
    // Recuadro ajustado a la prenda (con margen de 2 %).
    expect(mask.left, inInclusiveRange(25, 30));
    expect(mask.right, inInclusiveRange(70, 75));
    expect(mask.top, inInclusiveRange(15, 20));
    expect(mask.bottom, inInclusiveRange(100, 105));
  });

  test('tolera el grano de la foto y una sombra suave', () {
    final mask = computeBackgroundMask(
      image(
        100,
        100,
        background: white,
        noise: 6,
        shapes: [
          // Sombra apenas más oscura que el fondo, pegada a la prenda.
          (const Rect.fromLTRB(28, 72, 76, 80), [228, 228, 225]),
          (const Rect.fromLTRB(30, 20, 70, 72), red),
        ],
      ),
    )!;

    expect(mask.alpha[40 * 100 + 50], 255);
    expect(mask.alpha[76 * 100 + 50], 0, reason: 'la sombra es fondo');
  });

  test('conserva piezas grandes separadas (un par de zapatos)', () {
    final mask = computeBackgroundMask(
      image(
        120,
        80,
        background: white,
        shapes: [
          (const Rect.fromLTRB(10, 30, 50, 60), red),
          (const Rect.fromLTRB(70, 30, 110, 60), red),
          // Mancha diminuta que debe descartarse.
          (const Rect.fromLTRB(60, 5, 62, 7), red),
        ],
      ),
    )!;

    expect(mask.alpha[45 * 120 + 30], 255);
    expect(mask.alpha[45 * 120 + 90], 255);
    expect(mask.alpha[6 * 120 + 61], 0);
  });

  test('un fondo con mucho detalle no se recorta', () {
    final busy = image(80, 80, background: [128, 128, 128], noise: 120);
    expect(computeBackgroundMask(busy), isNull);
  });

  test('si todo es fondo o todo es prenda no hay recorte', () {
    expect(computeBackgroundMask(image(60, 60, background: white)), isNull);
    expect(
      computeBackgroundMask(
        image(
          60,
          60,
          background: white,
          shapes: [(const Rect.fromLTRB(1, 1, 59, 59), red)],
        ),
      ),
      isNull,
    );
  });

  testWidgets('genera un PNG transparente recortado a la prenda', (
    tester,
  ) async {
    await tester.runAsync(() async {
      // Foto sintética 200×240: fondo claro con una "prenda" roja.
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
        ..drawColor(const Color(0xFFF5F5F2), BlendMode.src)
        ..drawRect(
          const Rect.fromLTRB(60, 40, 140, 200),
          Paint()..color = const Color(0xFFB41E28),
        );
      final source = await recorder.endRecording().toImage(200, 240);
      final encoded = (await source.toByteData(format: ui.ImageByteFormat.png))!
          .buffer
          .asUint8List();

      final png = await removePlainBackground(encoded);
      expect(png, isNotNull);

      final codec = await ui.instantiateImageCodec(png!);
      final cutout = (await codec.getNextFrame()).image;
      // Recortado a la prenda (80×160) más el margen.
      expect(cutout.width, inInclusiveRange(80, 90));
      expect(cutout.height, inInclusiveRange(160, 172));
      final rgba = (await cutout.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!.buffer.asUint8List();
      expect(rgba[3], 0, reason: 'esquina transparente');
      final center =
          ((cutout.height ~/ 2) * cutout.width + cutout.width ~/ 2) * 4;
      expect(rgba[center + 3], 255, reason: 'prenda opaca');
      expect(rgba[center], greaterThan(150), reason: 'conserva el rojo');
    });
  });
}
