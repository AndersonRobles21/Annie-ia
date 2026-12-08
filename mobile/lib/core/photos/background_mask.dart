import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

/// Píxeles de entrada para calcular la máscara (RGBA, fila por fila).
class MaskInput {
  const MaskInput(this.rgba, this.width, this.height);

  final Uint8List rgba;
  final int width;
  final int height;
}

/// Resultado: alfa por píxel (0 fondo, 255 prenda) y el recuadro de la prenda.
class MaskResult {
  const MaskResult({
    required this.alpha,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final Uint8List alpha;
  final int left;
  final int top;

  /// Exclusivos.
  final int right;
  final int bottom;

  int get width => right - left;
  int get height => bottom - top;
}

/// Calcula qué píxeles son fondo en una foto con **fondo liso**.
///
/// Toma el color del borde de la foto como referencia y "inunda" desde los
/// bordes todos los píxeles parecidos y conectados; el resto es la prenda.
/// Devuelve `null` cuando el fondo no parece liso o el resultado no es
/// creíble (prenda diminuta o que ocupa toda la foto): en ese caso la app
/// usa la ilustración de la prenda.
///
/// Es una función pura (sin `dart:ui`) para poder ejecutarla en otro isolate
/// y probarla sin imágenes reales.
MaskResult? computeBackgroundMask(MaskInput input) {
  final w = input.width;
  final h = input.height;
  final px = input.rgba;
  if (w < 16 || h < 16 || px.length < w * h * 4) return null;

  // 1. Color de referencia del fondo: media y dispersión del borde (2 px).
  var n = 0;
  var sr = 0.0, sg = 0.0, sb = 0.0;
  var qr = 0.0, qg = 0.0, qb = 0.0;
  void sample(int x, int y) {
    final i = (y * w + x) * 4;
    final r = px[i].toDouble(),
        g = px[i + 1].toDouble(),
        b = px[i + 2].toDouble();
    sr += r;
    sg += g;
    sb += b;
    qr += r * r;
    qg += g * g;
    qb += b * b;
    n++;
  }

  for (var x = 0; x < w; x++) {
    for (final y in [0, 1, h - 2, h - 1]) {
      sample(x, y);
    }
  }
  for (var y = 2; y < h - 2; y++) {
    for (final x in [0, 1, w - 2, w - 1]) {
      sample(x, y);
    }
  }
  final mr = sr / n, mg = sg / n, mb = sb / n;
  final std = math.sqrt(
    ((qr / n - mr * mr) + (qg / n - mg * mg) + (qb / n - mb * mb)).clamp(
      0,
      double.infinity,
    ),
  );
  // Un borde muy variado indica que el fondo no es liso.
  if (std > 60) return null;

  // Tolerancia respecto del color de fondo (distancia RGB al cuadrado) y
  // entre vecinos (permite sombras suaves y degradados de luz).
  final tol = (std * 2.5 + 30).clamp(30.0, 90.0);
  final tolSq = tol * tol;
  const stepSq = 18.0 * 18.0;

  double distSqToBg(int i) {
    final dr = px[i] - mr, dg = px[i + 1] - mg, db = px[i + 2] - mb;
    return dr * dr + dg * dg + db * db;
  }

  double distSq(int a, int b) {
    final dr = px[a] - px[b],
        dg = px[a + 1] - px[b + 1],
        db = px[a + 2] - px[b + 2];
    return (dr * dr + dg * dg + db * db).toDouble();
  }

  // 2. Inundación desde los bordes.
  final background = Uint8List(w * h);
  final queue = Queue<int>();
  void seed(int x, int y) {
    final p = y * w + x;
    if (background[p] == 0 && distSqToBg(p * 4) <= tolSq) {
      background[p] = 1;
      queue.add(p);
    }
  }

  for (var x = 0; x < w; x++) {
    seed(x, 0);
    seed(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    seed(0, y);
    seed(w - 1, y);
  }
  while (queue.isNotEmpty) {
    final p = queue.removeFirst();
    final x = p % w, y = p ~/ w;
    for (final (nx, ny) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]) {
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      final q = ny * w + nx;
      if (background[q] != 0) continue;
      final qi = q * 4;
      if (distSqToBg(qi) <= tolSq && distSq(p * 4, qi) <= stepSq * 4) {
        background[q] = 1;
        queue.add(q);
      }
    }
  }

  // 3. Componentes de prenda: se descartan manchas pequeñas, pero se
  // conservan piezas grandes separadas (p. ej. un par de zapatos).
  final label = Int32List(w * h);
  final sizes = <int>[0];
  for (var p = 0; p < w * h; p++) {
    if (background[p] != 0 || label[p] != 0) continue;
    final id = sizes.length;
    var size = 0;
    label[p] = id;
    queue.add(p);
    while (queue.isNotEmpty) {
      final c = queue.removeFirst();
      size++;
      final x = c % w, y = c ~/ w;
      for (final (nx, ny) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]) {
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        final q = ny * w + nx;
        if (background[q] == 0 && label[q] == 0) {
          label[q] = id;
          queue.add(q);
        }
      }
    }
    sizes.add(size);
  }
  if (sizes.length == 1) return null; // Todo es fondo.
  final largest = sizes.reduce(math.max);
  final keep = [for (final s in sizes) s >= largest * 0.15 && s > 0];

  final alpha = Uint8List(w * h);
  var area = 0;
  var left = w, top = h, right = 0, bottom = 0;
  for (var p = 0; p < w * h; p++) {
    final id = label[p];
    if (id == 0 || !keep[id]) continue;
    alpha[p] = 255;
    area++;
    final x = p % w, y = p ~/ w;
    if (x < left) left = x;
    if (y < top) top = y;
    if (x + 1 > right) right = x + 1;
    if (y + 1 > bottom) bottom = y + 1;
  }

  // 4. Resultado creíble: la prenda ocupa entre el 3 % y el 92 % de la foto.
  final fraction = area / (w * h);
  if (fraction < 0.03 || fraction > 0.92) return null;

  // Margen de 2 % alrededor de la prenda.
  final pad = (math.max(w, h) * 0.02).round();
  return MaskResult(
    alpha: alpha,
    left: math.max(0, left - pad),
    top: math.max(0, top - pad),
    right: math.min(w, right + pad),
    bottom: math.min(h, bottom + pad),
  );
}
