import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../domain/avatar_look.dart';
import '../domain/avatar_style.dart';

/// Lienzo del avatar (unidades lógicas). Deja margen arriba y a los lados
/// para las manos levantadas.
const avatarCanvas = Size(300, 520);

/// Relación ancho/alto del avatar.
const avatarAspectRatio = 300 / 520;

const _cx = 150.0;

/// Margen superior: la figura se dibuja con la coronilla en y≈30 y los pies
/// en [_ground]; luego se baja [_topMargin].
const _topMargin = 40.0;
const _ground = 472.0;

/// Dibuja el avatar de frente: cuerpo (según género, contextura y estatura),
/// cara, pelo, pose y la ropa del outfit con sus colores.
class AvatarPainter extends CustomPainter {
  const AvatarPainter({
    required this.style,
    required this.look,
    required this.pose,
    this.headOnly = false,
  });

  final AvatarStyle style;
  final AvatarLook look;
  final AvatarPose pose;

  /// Solo cabeza y hombros (vistas previas del editor).
  final bool headOnly;

  @override
  void paint(Canvas canvas, Size size) => _paintFigure(
    canvas,
    size,
    style,
    headOnly: headOnly,
    (c) => _Figure(c, style, look, pose, headOnly: headOnly).draw(),
  );

  @override
  bool shouldRepaint(AvatarPainter old) =>
      old.style != style ||
      old.look != look ||
      old.pose != pose ||
      old.headOnly != headOnly;
}

/// Ubica la figura en [size] (encuadre, margen y estatura) y la dibuja.
void _paintFigure(
  Canvas canvas,
  Size size,
  AvatarStyle style,
  void Function(Canvas c) draw, {
  required bool headOnly,
}) {
  final view = headOnly
      ? Rect.fromCenter(
          center: const Offset(_cx, 66 + _topMargin),
          width: 120,
          height: 120,
        )
      : Offset.zero & avatarCanvas;
  final scale = math.min(size.width / view.width, size.height / view.height);
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..translate(
      (size.width - view.width * scale) / 2,
      (size.height - view.height * scale) / 2,
    )
    ..scale(scale)
    ..translate(-view.left, -view.top + _topMargin);
  if (!headOnly) {
    // La estatura escala la figura desde los pies.
    final h = style.height.factor;
    canvas
      ..translate(_cx, _ground)
      ..scale(h)
      ..translate(-_cx, -_ground);
  }
  draw(canvas);
  canvas.restore();
}

/// Párpados del avatar, en una capa aparte y liviana: parpadear repinta
/// solo esto, no el avatar entero. [closed] va de 0 (abiertos) a 1.
class AvatarBlinkPainter extends CustomPainter {
  AvatarBlinkPainter({
    required this.style,
    required this.pose,
    required this.closed,
  }) : super(repaint: closed);

  final AvatarStyle style;
  final AvatarPose pose;
  final Animation<double> closed;

  @override
  void paint(Canvas canvas, Size size) {
    final t = closed.value;
    if (t <= 0) return;
    _paintFigure(
      canvas,
      size,
      style,
      headOnly: false,
      (c) => _Figure(
        c,
        style,
        AvatarLook.empty,
        pose,
        headOnly: false,
      ).drawLids(t),
    );
  }

  @override
  bool shouldRepaint(AvatarBlinkPainter old) =>
      old.style != style || old.pose != pose || old.closed != closed;
}

Color _shade(Color c, [double t = 0.18]) => Color.lerp(c, Colors.black, t)!;
Color _tint(Color c, [double t = 0.3]) => Color.lerp(c, Colors.white, t)!;
Paint _fill(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;
Paint _stroke(Color c, double width) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _blur(Color c, double sigma) =>
    _fill(c)..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

const _ink = Color(0xFF2B2230);

/// Contorno de una pieza: su mismo tono, más oscuro.
Color _lineOf(Color c) => Color.lerp(c, _ink, 0.45)!;

// ------------------------------------------------------ formas ya calculadas
//
// Unir, restar o recortar formas (`Path.combine`) es lo que más cuesta del
// dibujo: hace falta un centenar por avatar. Por eso se guardan.
//
// Cada forma creada con [_keyed] se guarda bajo una clave con las medidas
// exactas que la definen (centros, radios, puntos...) y lleva un número
// propio. Las uniones y restas entre formas numeradas se guardan con los
// números de sus partes. Así, cambiar de ropa o mover un deslizador vuelve
// a calcular solo lo que cambió, y el resultado es idéntico al de calcularlo
// de nuevo. Las formas sin número (las que se arman a mano en el momento)
// se combinan sin guardar.
//
// Las formas guardadas se comparten: no se deben modificar después de
// crearlas (`shift` y `transform` devuelven formas nuevas, eso está bien).

final _shapeIds = Expando<int>('forma del avatar');
final _shapes = <Object, Path>{};
var _nextShapeId = 0;

/// Cuántas formas se guardan como máximo; al pasarse se descartan las que
/// llevan más tiempo sin usarse. Alcanza para varias personas y outfits.
const _maxShapes = 2000;

/// Cantidad de formas guardadas (para las pruebas).
@visibleForTesting
int get avatarShapeCacheSize => _shapes.length;

/// Olvida las formas guardadas (para comparar con un dibujo desde cero).
@visibleForTesting
void clearAvatarShapeCache() => _shapes.clear();

/// La forma guardada bajo [key], o la que arma [build] (que debe depender
/// solo de [key]).
Path _keyed(Object key, Path Function() build) {
  final hit = _shapes.remove(key);
  if (hit != null) return _shapes[key] = hit;
  final path = build();
  _shapeIds[path] ??= _nextShapeId++;
  _shapes[key] = path;
  if (_shapes.length > _maxShapes) _shapes.remove(_shapes.keys.first);
  return path;
}

/// `Path.combine`, guardando el resultado si las dos formas están numeradas.
Path _combine(PathOperation op, Path a, Path b) {
  final ia = _shapeIds[a];
  final ib = _shapeIds[b];
  if (ia == null || ib == null) return Path.combine(op, a, b);
  return _keyed((op, ia, ib), () => Path.combine(op, a, b));
}

/// `path.shift(offset)`, conservando el número si [path] lo tiene.
Path _shift(Path path, Offset offset) {
  final id = _shapeIds[path];
  if (id == null) return path.shift(offset);
  return _keyed((#shift, id, offset), () => path.shift(offset));
}

Path _rect(Rect r) => _keyed((#rect, r), () => Path()..addRect(r));

Path _oval(Rect r) => _keyed((#oval, r), () => Path()..addOval(r));

Path _rrect(RRect r) => _keyed((#rrect, r), () => Path()..addRRect(r));

/// Une varias formas en una sola silueta.
Path _union(Iterable<Path> parts) {
  Path? out;
  for (final p in parts) {
    out = out == null ? p : _combine(PathOperation.union, out, p);
  }
  return out ?? Path();
}

/// Cápsula que se estrecha de [ra] (en [a]) a [rb] (en [b]).
Path _capsulePath(Offset a, Offset b, double ra, double rb) =>
    _keyed((#capsule, a, b, ra, rb), () => _buildCapsule(a, b, ra, rb));

Path _buildCapsule(Offset a, Offset b, double ra, double rb) {
  final ends = [
    Path()..addOval(Rect.fromCircle(center: a, radius: ra)),
    Path()..addOval(Rect.fromCircle(center: b, radius: rb)),
  ];
  final d = b - a;
  final len = d.distance;
  if (len <= 0.01) return _union(ends);
  final n = Offset(-d.dy / len, d.dx / len);
  final body = Path()
    ..moveTo(a.dx + n.dx * ra, a.dy + n.dy * ra)
    ..lineTo(b.dx + n.dx * rb, b.dy + n.dy * rb)
    ..lineTo(b.dx - n.dx * rb, b.dy - n.dy * rb)
    ..lineTo(a.dx - n.dx * ra, a.dy - n.dy * ra)
    ..close();
  return _union([body, ...ends]);
}

/// Brazo: hombro, codo y muñeca ya ubicados según la pose.
class _Arm {
  const _Arm(this.side, this.shoulder, this.elbow, this.wrist, this.hand);

  /// -1 a la izquierda del lienzo, 1 a la derecha.
  final double side;
  final Offset shoulder;
  final Offset elbow;
  final Offset wrist;
  final _Hand hand;
}

enum _Hand { fist, open, hidden }

/// Junta las formas del pelo por color para pintarlas unidas, con volumen.
class _Sink {
  final fills = <Color, List<Path>>{};

  /// Formas semitransparentes y trazos: se pintan tal cual, encima.
  final details = <(Path, Paint)>[];

  void drawPath(Path p, Paint paint) {
    if (paint.style == PaintingStyle.stroke || paint.color.a < 1) {
      details.add((p, paint));
    } else {
      (fills[paint.color] ??= []).add(p);
    }
  }

  void drawRRect(RRect r, Paint paint) => drawPath(Path()..addRRect(r), paint);

  void drawOval(Rect r, Paint paint) => drawPath(Path()..addOval(r), paint);

  void drawCircle(Offset o, double r, Paint paint) =>
      drawOval(Rect.fromCircle(center: o, radius: r), paint);

  void drawLine(Offset a, Offset b, Paint paint) => drawPath(
    Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy),
    paint,
  );

  void capsule(Offset a, Offset b, double ra, double rb, Paint paint) =>
      drawPath(_capsulePath(a, b, ra, rb), paint);
}

class _Figure {
  _Figure(this.c, this.style, this.look, this.pose, {required this.headOnly}) {
    final g = style.gender;
    double pick(double female, double other, double male) => switch (g) {
      AvatarGender.female => female,
      AvatarGender.male => male,
      _ => other,
    };
    final b = style.build.factor - 1;
    final p = style.proportions;
    // Busto: de 0 (plano) a 1 (grande). El deslizador parte del valor que
    // da el género.
    bust = (pick(0.5, 0.28, 0) + p[BodySlider.bust] * 0.5).clamp(0.0, 1.0);
    // El cuerpo de hombre: espalda y pecho anchos, cintura recta, cuello y
    // brazos más gruesos.
    shoulder =
        pick(41, 46, 57) *
        (1 + b * 0.55) *
        (1 + p[BodySlider.shoulders] * 0.16);
    chest = pick(37, 41, 52) * (1 + b * 0.9) + bust * 5;
    waist = pick(27, 33, 43) * (1 + b * 1.6) * (1 + p[BodySlider.waist] * 0.22);
    hip = pick(44, 42, 44) * (1 + b * 1.1) * (1 + p[BodySlider.hips] * 0.2);
    neck = pick(7.5, 9, 12.5) * (1 + b * 0.6);
    limb = (1 + b * 0.85) * pick(0.95, 1, 1.22);
    armLimb = limb * (1 + p[BodySlider.arms] * 0.25);
    upperArmR = pick(7.5, 8, 9) * armLimb;
    thickLegs = pick(1, 1.03, 1.14) * (1 + p[BodySlider.thighs] * 0.22);
    legLimb = limb * (1 + p[BodySlider.thighs] * 0.12);
    // Piernas más largas suben todo el cuerpo (los pies quedan en el suelo).
    lift = headOnly ? 0 : p[BodySlider.legLength] * 16;
    final (
      double width,
      double jawWidth,
      double chinY,
    ) = switch (style.faceShape) {
      FaceShape.oval => (0, 0, 96),
      FaceShape.round => (2, 0.25, 94),
      FaceShape.square => (1.5, 0.35, 96),
      FaceShape.long => (-1.5, -0.05, 100),
      FaceShape.heart => (1, -0.2, 97),
    };
    headRx = pick(24, 25, 27.5) + width;
    jaw = (pick(0.45, 0.6, 0.85) + jawWidth).clamp(0.25, 1.0);
    chin = chinY;
    skin = style.skin.base;
    skinShadow = style.skin.shadow;
    cloth = style.hairColor.color;
    hair = style.hairStyle.isCovering
        ? HairColor.darkBrown.color
        : style.hairColor.color;
  }

  final Canvas c;
  final AvatarStyle style;
  final AvatarLook look;
  final AvatarPose pose;
  final bool headOnly;

  late final double shoulder, chest, waist, hip, neck, limb, upperArmR;
  late final double headRx, jaw, chin, thickLegs;
  late final double bust, armLimb, legLimb, lift;
  late final Color skin, skinShadow, hair, cloth;

  static const _headTop = 34.0;
  static const _headMid = 64.0;

  /// Barba y bigote; el avatar de mujer no los lleva (aunque estén guardados
  /// de antes de elegir el género).
  FacialHair get _facialHair =>
      style.allowsFacialHair ? style.facialHair : FacialHair.none;

  // ---------------------------------------------------------------- figura

  void draw() {
    if (!headOnly) {
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(_cx, _ground + 1),
          width: hip * 2 + 56,
          height: 14,
        ),
        _blur(Colors.black.withValues(alpha: 0.13), 4),
      );
    }
    _lifted(() {
      if (_hairShape(_hairBack) != null) _paintHair(front: false);
      _neck();
      c.drawPath(_torso(), _fill(skin));
    });
    if (!headOnly) {
      _legs();
      _bootShafts();
      _bottoms();
      _shoes();
    }
    _lifted(() {
      _top();
      _outer();
      // El borde de arriba de la ropa cruza el cuello: se vuelve a pintar
      // el cuello por encima.
      c
        ..save()
        ..clipRect(const Rect.fromLTRB(0, 0, 300, 106.5));
      _neck();
      c.restore();
      _scarf();
      if (!headOnly) {
        _bag();
        for (final arm in _arms()) {
          _drawArm(arm);
        }
      }
      _head();
    });
  }

  /// Dibuja la parte del cuerpo que va de la cadera hacia arriba, desplazada
  /// según el largo de las piernas.
  void _lifted(void Function() paint) {
    if (lift == 0) return paint();
    c
      ..save()
      ..translate(0, -lift);
    paint();
    c.restore();
  }

  /// Busto sobre la prenda de arriba: brillo arriba y sombra difusa debajo.
  void _bust(Color color) {
    if (bust < 0.06) return;
    final r = 9 + bust * 11;
    final y = 146 + bust * 4;
    final dx = chest * 0.38;
    final under = _blur(_shade(color, 0.26).withValues(alpha: 0.42), 1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 + bust * 2
      ..strokeCap = StrokeCap.round;
    final light = _blur(Colors.white.withValues(alpha: 0.17), r * 0.4);
    for (final s in const [-1.0, 1.0]) {
      final rect = Rect.fromCenter(
        center: Offset(_cx + s * dx, y),
        width: r * 2.1,
        height: r * 1.55,
      );
      c
        ..drawOval(
          rect.deflate(r * 0.24).shift(Offset(-r * 0.12, -r * 0.18)),
          light,
        )
        ..drawArc(rect, 0.35, math.pi - 0.7, false, under);
    }
  }

  /// Silueta del torso, de los hombros hasta [bottom]. [grow] la ensancha
  /// (la ropa va un poco por fuera del cuerpo) y [flare] abre el ruedo.
  Path _torso({double grow = 0, double bottom = 270, double flare = 0}) {
    final nk = neck + 3 + grow;
    final sh = shoulder + grow;
    final ch = chest + grow;
    final wa = waist + grow;
    final hi = hip + grow;
    final ys = 110 - grow * 0.5;
    final segs = <List<Offset>>[
      [Offset(nk + 8, ys), Offset(sh - 8, ys + 1), Offset(sh, ys + 10)],
      [Offset(sh + 3, ys + 20), Offset(ch, 128), Offset(ch, 146)],
      [Offset(ch, 168), Offset(wa, 176), Offset(wa, 196)],
      [Offset(wa, 214), Offset(hi, 222), Offset(hi, 240)],
      if (bottom > 240)
        [
          Offset(hi, 254),
          Offset(hi + flare, bottom - 20),
          Offset(hi + flare, bottom),
        ],
    ];
    return _keyed((
      #torso,
      nk,
      sh,
      ch,
      wa,
      hi,
      ys,
      bottom,
      flare,
    ), () => _mirrored(Offset(nk, ys - 4), segs));
  }

  /// Arma un contorno simétrico: cada punto es (media anchura, y).
  Path _mirrored(Offset start, List<List<Offset>> segs) {
    final p = Path()..moveTo(_cx - start.dx, start.dy);
    for (final s in segs) {
      p.cubicTo(
        _cx - s[0].dx,
        s[0].dy,
        _cx - s[1].dx,
        s[1].dy,
        _cx - s[2].dx,
        s[2].dy,
      );
    }
    final last = segs.last[2];
    p.lineTo(_cx + last.dx, last.dy);
    for (var i = segs.length - 1; i >= 0; i--) {
      final s = segs[i];
      final end = i == 0 ? start : segs[i - 1][2];
      p.cubicTo(
        _cx + s[1].dx,
        s[1].dy,
        _cx + s[0].dx,
        s[0].dy,
        _cx + end.dx,
        end.dy,
      );
    }
    return p..close();
  }

  /// La parte de [path] entre [top] y [bottom].
  Path _clipY(Path path, double top, double bottom) => _combine(
    PathOperation.intersect,
    path,
    _rect(Rect.fromLTRB(-200, top, 500, bottom)),
  );

  /// Dibuja [path] solo entre [top] y [bottom].
  void _band(Path path, double top, double bottom, Paint paint) {
    c
      ..save()
      ..clipRect(Rect.fromLTRB(-200, top, 500, bottom))
      ..drawPath(path, paint)
      ..restore();
  }

  /// Grosor del contorno (la mitad que queda por fuera de la pieza).
  static const _outline = 1.25;

  /// Pinta una pieza con volumen, con la luz arriba a la izquierda: contorno
  /// del mismo tono, sombra en el lado derecho y abajo ([depth] es su
  /// ancho) y un brillo suave arriba a la izquierda.
  void _solid(
    Path path,
    Color color, {
    double depth = 3,
    double shadow = 0.2,
    double gloss = 0.14,
    Color? line,
  }) {
    c
      ..drawPath(path, _stroke(line ?? _lineOf(color), _outline * 2))
      ..drawPath(path, _fill(_shade(color, shadow)))
      ..save()
      ..clipPath(path)
      ..drawPath(
        path.shift(Offset(-depth, -depth * 0.4)),
        _blur(color, depth * 0.35),
      );
    if (gloss > 0) {
      final lit = _combine(
        PathOperation.difference,
        path,
        _shift(path, Offset(depth * 0.7, depth * 0.7)),
      );
      c.drawPath(
        lit,
        _blur(Colors.white.withValues(alpha: gloss), depth * 0.3),
      );
    }
    c.restore();
  }

  /// Sombra difusa de [shape] sobre lo que está debajo, recortada a [on].
  void _castShadow(Path shape, Path on, Offset offset, {double alpha = 0.16}) {
    c
      ..save()
      ..clipPath(on)
      ..drawPath(shape.shift(offset), _blur(_ink.withValues(alpha: alpha), 3))
      ..restore();
  }

  void _neck() {
    _solid(
      _rrect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(_cx - neck, 80, _cx + neck, 114),
          Radius.circular(neck * 0.6),
        ),
      ),
      skin,
      depth: neck * 0.45,
      line: _lineOf(skinShadow),
    );
    // Sombra de la barbilla.
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(_cx, 93),
        width: neck * 2.1,
        height: 12,
      ),
      _blur(skinShadow, 2.5),
    );
  }

  // ----------------------------------------------------------------- piernas

  ({Offset hip, Offset knee, Offset ankle}) _leg(double s) {
    final out = pose == AvatarPose.casual && s < 0 ? 1.0 : 0.0;
    const ankleY = 452.0;
    final hipY = 250 - lift;
    // La rodilla queda a la misma proporción del largo de la pierna.
    final kneeY = hipY + (ankleY - hipY) * (112 / 202);
    return (
      hip: Offset(_cx + s * hip * 0.47, hipY),
      knee: Offset(_cx + s * (hip * 0.36 + out * 6), kneeY),
      ankle: Offset(_cx + s * (hip * 0.34 + out * 14), ankleY),
    );
  }

  double get _thighR => (hip * 0.5 + 1) * thickLegs;
  double get _kneeR => 10.5 * legLimb;
  double get _ankleR => 6 * legLimb;

  Color get _skinLine => _lineOf(skinShadow);

  void _legs() {
    for (final s in const [-1.0, 1.0]) {
      final l = _leg(s);
      _solid(
        _union([
          _capsulePath(l.hip, l.knee, _thighR, _kneeR),
          _capsulePath(l.knee, l.ankle, _kneeR, _ankleR),
        ]),
        skin,
        depth: 4,
        line: _skinLine,
      );
    }
  }

  void _bootShafts() {
    if (look.shoes != ShoeKind.boots) return;
    for (final s in const [-1.0, 1.0]) {
      final a = _leg(s).ankle;
      final w = _ankleR + 4.5;
      _solid(
        _rrect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(a.dx - w, 398, a.dx + w, 458),
            const Radius.circular(4),
          ),
        ),
        look.shoesColor,
        depth: 4,
      );
      c.drawLine(
        Offset(a.dx - w + 1, 404),
        Offset(a.dx + w - 1, 404),
        _stroke(_shade(look.shoesColor, 0.25), 1.5),
      );
    }
  }

  void _shoes() {
    final color = look.shoesColor;
    for (final s in const [-1.0, 1.0]) {
      final a = _leg(s).ankle;
      final x = a.dx + s * 4;
      final rect = Rect.fromLTRB(x - 13, 449, x + 13, 473);
      final shape = RRect.fromRectAndCorners(
        rect,
        topLeft: const Radius.circular(10),
        topRight: const Radius.circular(10),
        bottomLeft: const Radius.circular(5),
        bottomRight: const Radius.circular(5),
      );
      _solid(_rrect(shape), color, depth: 4);
      switch (look.shoes) {
        case ShoeKind.sneakers:
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(x - 13.5, 466, x + 13.5, 473),
              const Radius.circular(3),
            ),
            _fill(const Color(0xFFF7F5F0)),
          );
          final lace = _stroke(_tint(color, 0.55), 1.3);
          c
            ..drawLine(Offset(x - 4, 455), Offset(x + 4, 455), lace)
            ..drawLine(Offset(x - 4, 459), Offset(x + 4, 459), lace);
        case ShoeKind.boots:
          c.drawRect(
            Rect.fromLTRB(x - 13, 469, x + 13, 473),
            _fill(_shade(color, 0.35)),
          );
        case ShoeKind.plain:
          c.drawLine(
            Offset(x - 9, 470),
            Offset(x + 9, 470),
            _stroke(_tint(color, 0.15), 1.2),
          );
      }
    }
  }

  void _bottoms() {
    final color = look.bottomColor;
    switch (look.bottom) {
      case BottomKind.pants || BottomKind.jeans:
        _solid(
          _union([
            _shift(_clipY(_torso(grow: 2), 222, 272), Offset(0, -lift)),
            for (final s in const [-1.0, 1.0])
              () {
                final l = _leg(s);
                final hem = Offset.lerp(l.knee, l.ankle, 0.97)!;
                return _union([
                  _capsulePath(l.hip, l.knee, _thighR + 2.5, _kneeR + 3),
                  _capsulePath(l.knee, hem, _kneeR + 3, _ankleR + 4.5),
                ]);
              }(),
          ]),
          color,
          depth: 5,
        );
        // Entrepierna.
        final mid = _leg(-1).knee.dy;
        c.drawPath(
          Path()
            ..moveTo(_cx, 262 - lift)
            ..quadraticBezierTo(_cx, (262 - lift + mid) / 2, _cx, mid - 20),
          _stroke(_shade(color, 0.3), 1.2),
        );
        // Cintura y bragueta.
        _lifted(() {
          _band(_torso(grow: 2.5), 222, 229, _fill(_shade(color, 0.12)));
          c.drawLine(
            const Offset(_cx, 230),
            const Offset(_cx, 258),
            _stroke(_shade(color, 0.22), 1.2),
          );
        });
        if (look.bottom == BottomKind.jeans) {
          final stitch = _stroke(_tint(color, 0.4), 1);
          for (final s in const [-1.0, 1.0]) {
            final l = _leg(s);
            final outer = Offset(s * (_thighR + 1), 0);
            c.drawLine(
              l.hip + outer,
              l.knee + Offset(s * (_kneeR + 1.5), 0),
              stitch,
            );
            _lifted(
              () => c.drawPath(
                Path()
                  ..moveTo(_cx + s * (hip * 0.95), 232)
                  ..quadraticBezierTo(
                    _cx + s * (hip * 0.6),
                    236,
                    _cx + s * (hip * 0.55),
                    229,
                  ),
                stitch,
              ),
            );
          }
        } else {
          final crease = _stroke(_shade(color, 0.12), 1);
          for (final s in const [-1.0, 1.0]) {
            final l = _leg(s);
            c.drawLine(l.hip + const Offset(0, 14), l.ankle, crease);
          }
        }
      case BottomKind.skirt || BottomKind.dress:
        _lifted(_skirt);
    }
  }

  /// Falda o parte de abajo del vestido (cuelgan de la cintura).
  void _skirt() {
    final color = look.bottomColor;
    switch (look.bottom) {
      case BottomKind.pants || BottomKind.jeans:
        return;
      case BottomKind.skirt:
        final top = waist + (hip - waist) * 0.6 + 2;
        final p = _keyed(
          (#skirt, top, hip),
          () => _mirrored(Offset(top, 222), [
            [Offset(top, 230), Offset(hip + 2, 232), Offset(hip + 2, 240)],
            [
              Offset(hip + 4, 270),
              Offset(hip + 16, 320),
              Offset(hip + 20, 342),
            ],
          ]),
        );
        _solid(p, color, depth: 6);
        _band(_torso(grow: 2.5), 222, 228, _fill(_shade(color, 0.12)));
        final fold = _stroke(_shade(color, 0.12), 1.2);
        for (final s in const [-0.45, 0.45]) {
          c.drawLine(
            Offset(_cx + s * hip, 250),
            Offset(_cx + s * (hip + 18), 340),
            fold,
          );
        }
      case BottomKind.dress:
        final p = _keyed(
          (#dress, waist, hip),
          () => _mirrored(Offset(waist + 2, 196), [
            [
              Offset(waist + 2, 214),
              Offset(hip + 3, 222),
              Offset(hip + 3, 240),
            ],
            [
              Offset(hip + 6, 280),
              Offset(hip + 22, 330),
              Offset(hip + 26, 352),
            ],
          ]),
        );
        _solid(p, color, depth: 6);
        final fold = _stroke(_shade(color, 0.12), 1.2);
        for (final s in const [-0.4, 0.0, 0.4]) {
          c.drawLine(
            Offset(_cx + s * hip, 262),
            Offset(_cx + s * (hip + 26), 350),
            fold,
          );
        }
    }
  }

  // ------------------------------------------------------------------- torso

  void _top() {
    final color = look.topColor;
    final hem = switch (look.top) {
      TopKind.tshirt => 248.0,
      TopKind.shirt => 250.0,
      TopKind.sweater => 250.0,
      TopKind.blouse => 246.0,
      TopKind.dress => 206.0,
    };
    final shape = _clipY(_torso(grow: 2), 0, hem);
    if (look.top != TopKind.dress) {
      // Sombra del ruedo sobre la prenda de abajo.
      _castShadow(
        shape,
        _clipY(_torso(grow: 3, bottom: 360, flare: 20), hem, hem + 14),
        const Offset(1, 3),
      );
    }
    _solid(shape, color, depth: 7);
    _bust(color);
    if (look.top == TopKind.sweater) {
      _band(_torso(grow: 2.5), hem - 8, hem, _fill(_shade(color, 0.12)));
    }
    if (look.top == TopKind.dress) {
      _band(_torso(grow: 2.5), 194, 202, _fill(_shade(color, 0.1)));
    }
    if (look.outer == null) _neckline();
    if (look.top == TopKind.shirt && look.outer == null) {
      final line = _stroke(_shade(color, 0.2), 1.2);
      c.drawLine(const Offset(_cx, 118), Offset(_cx, hem - 2), line);
      for (var y = 130.0; y < hem - 8; y += 24) {
        c.drawCircle(Offset(_cx + 3, y), 1.6, _fill(_shade(color, 0.3)));
      }
    }
  }

  /// Escote de la prenda de arriba (también se ve bajo el abrigo).
  void _neckline() {
    final color = look.topColor;
    final nk = neck + 3;
    switch (look.top) {
      case TopKind.tshirt:
        final r = Rect.fromLTWH(_cx - nk, 100, nk * 2, 16);
        c
          ..drawOval(r, _fill(skin))
          ..drawArc(
            r,
            0.15,
            math.pi - 0.3,
            false,
            _stroke(_shade(color, 0.15), 2),
          );
      case TopKind.sweater:
        final r = Rect.fromLTWH(_cx - nk + 1, 100, nk * 2 - 2, 12);
        c
          ..drawOval(r, _fill(skin))
          ..drawArc(
            r.inflate(1.5),
            0.1,
            math.pi - 0.2,
            false,
            _stroke(_shade(color, 0.15), 3.5),
          );
      case TopKind.dress:
        c.drawOval(
          Rect.fromLTWH(_cx - nk - 5, 98, (nk + 5) * 2, 24),
          _fill(skin),
        );
      case TopKind.blouse:
        c.drawPath(
          Path()
            ..moveTo(_cx - nk - 2, 104)
            ..lineTo(_cx + nk + 2, 104)
            ..lineTo(_cx, 136)
            ..close(),
          _fill(skin),
        );
      case TopKind.shirt:
        c.drawPath(
          Path()
            ..moveTo(_cx - nk + 1, 104)
            ..lineTo(_cx + nk - 1, 104)
            ..lineTo(_cx, 119)
            ..close(),
          _fill(skin),
        );
        final collar = _fill(_tint(color, 0.18));
        for (final s in const [-1.0, 1.0]) {
          c.drawPath(
            Path()
              ..moveTo(_cx + s * (nk + 1), 102)
              ..lineTo(_cx + s * 1, 120)
              ..lineTo(_cx + s * (nk + 9), 121)
              ..close(),
            collar,
          );
        }
    }
  }

  void _outer() {
    final kind = look.outer;
    final color = look.outerColor;
    if (kind == null || color == null) return;
    final coat = kind == OuterKind.coat;
    final body = _torso(grow: 4, bottom: coat ? 352 : 264, flare: coat ? 9 : 1);
    _castShadow(
      body,
      _clipY(_torso(grow: 3, bottom: 380, flare: 30), coat ? 340 : 250, 400),
      const Offset(1, 3),
    );
    _solid(body, color, depth: 8);
    _bust(color);
    final vY = coat ? 172.0 : 184.0;
    final nk = neck + 4;
    // Abertura delantera: se ve la prenda de abajo (con su busto).
    final opening = _keyed(
      (#opening, nk, vY),
      () => Path()
        ..moveTo(_cx - nk - 1, 104)
        ..lineTo(_cx + nk + 1, 104)
        ..lineTo(_cx, vY)
        ..close(),
    );
    c
      ..drawPath(opening, _fill(look.topColor))
      ..save()
      ..clipPath(opening);
    _bust(look.topColor);
    c.restore();
    _neckline();
    // Sombra de la abertura y solapas.
    _castShadow(
      _combine(
        PathOperation.difference,
        _rect(opening.getBounds().inflate(20)),
        opening,
      ),
      opening,
      const Offset(0, 1.5),
      alpha: 0.22,
    );
    for (final s in const [-1.0, 1.0]) {
      _solid(
        _keyed(
          (#lapel, s, nk, vY),
          () => Path()
            ..moveTo(_cx + s * (nk + 1), 104)
            ..lineTo(_cx + s * (nk + 15), 132)
            ..lineTo(_cx + s * (nk + 8), 138)
            ..lineTo(_cx, vY)
            ..lineTo(_cx + s * (nk - 1), 108)
            ..close(),
        ),
        _shade(color, 0.08),
        depth: 2,
      );
    }
    final edge = _stroke(_shade(color, 0.25), 1.2);
    c.drawLine(Offset(_cx, vY), Offset(_cx, coat ? 350 : 262), edge);
    final button = _fill(_shade(color, 0.35));
    if (coat) {
      // Cinturón y doble fila de botones.
      _band(_torso(grow: 4.5), 194, 204, _fill(_shade(color, 0.15)));
      for (final y in const [182.0, 222.0, 250.0]) {
        c
          ..drawCircle(Offset(_cx - 9, y), 2.4, button)
          ..drawCircle(Offset(_cx + 9, y), 2.4, button);
      }
    } else {
      c.drawCircle(Offset(_cx, vY + 16), 2.6, button);
    }
  }

  void _scarf() {
    final color = look.scarfColor;
    if (color == null || style.hairStyle == HairStyle.hijab) return;
    final nk = neck + 9;
    final tailTop = Offset(_cx + neck, 110);
    const tailEnd = Offset(_cx + 18, 176);
    _solid(_capsulePath(tailTop, tailEnd, 7, 6.5), color, depth: 3);
    _solid(
      _rrect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(_cx - nk, 99, _cx + nk, 115),
          const Radius.circular(8),
        ),
      ),
      color,
      depth: 3,
    );
    final fringe = _stroke(_shade(color, 0.2), 1.2);
    for (var i = -1; i <= 1; i++) {
      final x = tailEnd.dx + i * 3.5;
      c.drawLine(Offset(x, tailEnd.dy + 4), Offset(x, tailEnd.dy + 10), fringe);
    }
    c.drawLine(
      Offset(_cx - nk + 6, 107),
      Offset(_cx + nk - 6, 107),
      _stroke(_shade(color, 0.12), 1.2),
    );
  }

  void _bag() {
    final color = look.bagColor;
    if (color == null) return;
    final x = _cx + math.max(hip, waist) + 4;
    c.drawLine(
      Offset(_cx - shoulder + 12, 114),
      Offset(x + 6, 226),
      _stroke(_shade(color, 0.25), 3),
    );
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(x - 8, 222, x + 26, 252),
      const Radius.circular(6),
    );
    _solid(_rrect(body), color, depth: 5);
    c.drawPath(
      Path()
        ..moveTo(x - 8, 228)
        ..quadraticBezierTo(x - 8, 222, x - 2, 222)
        ..lineTo(x + 20, 222)
        ..quadraticBezierTo(x + 26, 222, x + 26, 228)
        ..lineTo(x + 26, 234)
        ..quadraticBezierTo(x + 9, 240, x - 8, 234)
        ..close(),
      _fill(_shade(color, 0.15)),
    );
    c.drawCircle(Offset(x + 9, 237), 2.2, _fill(_tint(color, 0.5)));
  }

  // ------------------------------------------------------------------- brazos

  List<_Arm> _arms() {
    const upper = 70.0;
    const fore = 64.0;
    final hanging = _hangingAngle(upper, fore);
    (double, double, _Hand) angles(double s) => switch (pose) {
      AvatarPose.standing => (hanging, 0.06, _Hand.fist),
      AvatarPose.waving =>
        s > 0 ? (2.05, 2.9, _Hand.open) : (hanging, 0.06, _Hand.fist),
      AvatarPose.handsOnHips => (0.75, -0.95, _Hand.fist),
      AvatarPose.casual =>
        s > 0 ? (0.75, -0.95, _Hand.fist) : (hanging, 0.06, _Hand.fist),
      AvatarPose.armsCrossed => (0.12, -1.72, _Hand.hidden),
      AvatarPose.cheering => (2.4, 2.78, _Hand.open),
    };
    Offset dir(double a, double s) => Offset(s * math.sin(a), math.cos(a));
    final order = pose == AvatarPose.armsCrossed
        ? const [-1.0, 1.0]
        : const [1.0, -1.0];
    return [
      for (final s in order)
        () {
          final (a1, a2, hand) = angles(s);
          final sh = Offset(_cx + s * (shoulder - 8), 121);
          final el = sh + dir(a1, s) * upper;
          final wr = el + dir(a2, s) * fore;
          return _Arm(s, sh, el, wr, hand);
        }(),
    ];
  }

  /// Ángulo del brazo colgando para que la mano no se meta en la cadera.
  double _hangingAngle(double upper, double fore) {
    final need = math.max(hip, waist) + 11 * armLimb;
    final x = (need - (shoulder - 8) - fore * math.sin(0.06)) / upper;
    return math.asin(x.clamp(math.sin(0.1), math.sin(0.55)));
  }

  void _drawArm(_Arm arm) {
    final elbowR = 6.5 * armLimb;
    final wristR = 5 * math.sqrt(armLimb);
    var limbShape = _union([
      _capsulePath(arm.shoulder, arm.elbow, upperArmR, elbowR),
      _capsulePath(arm.elbow, arm.wrist, elbowR, wristR),
    ]);

    // Manga: de la ropa de abrigo, o de la prenda de arriba.
    final outer = look.outerColor;
    final (Color color, double length, double extra) = outer != null
        ? (outer, 1.94, 3.5)
        : switch (look.top) {
            TopKind.tshirt => (look.topColor, 0.45, 2.5),
            TopKind.dress => (look.topColor, 0.32, 2.5),
            TopKind.blouse => (look.topColor, 1.55, 3.5),
            TopKind.shirt => (look.topColor, 1.95, 2.5),
            TopKind.sweater => (look.topColor, 1.95, 3.0),
          };
    final Offset end;
    Path sleeve;
    final shoulderCap = _oval(
      Rect.fromCircle(center: arm.shoulder, radius: upperArmR + extra + 1),
    );
    if (length <= 1) {
      end = Offset.lerp(arm.shoulder, arm.elbow, length)!;
      sleeve = _union([
        shoulderCap,
        _capsulePath(
          arm.shoulder,
          end,
          upperArmR + extra,
          upperArmR + extra - 0.5,
        ),
      ]);
    } else {
      end = Offset.lerp(arm.elbow, arm.wrist, length - 1)!;
      sleeve = _union([
        shoulderCap,
        _capsulePath(
          arm.shoulder,
          arm.elbow,
          upperArmR + extra,
          elbowR + extra,
        ),
        _capsulePath(arm.elbow, end, elbowR + extra, wristR + extra),
      ]);
    }

    // Mano.
    final d = arm.wrist - arm.elbow;
    final u = d / d.distance;
    final handR = 7.5 * math.sqrt(armLimb);
    Path? hand;
    switch (arm.hand) {
      case _Hand.hidden:
        break;
      case _Hand.fist:
        hand = _oval(Rect.fromCircle(center: arm.wrist + u * 5, radius: handR));
      case _Hand.open:
        hand = _openHand(arm, u, handR);
    }

    // Con el brazo hacia abajo, el hombro sigue la línea de la prenda: sin
    // esto la manga asoma como una bola por encima del hombro.
    if (arm.elbow.dy > arm.shoulder.dy) {
      // Detrás del hombro (en el eje del brazo) se conserva solo lo que cae
      // dentro de la prenda o de un domo del ancho de la manga, apoyado en
      // la línea de los hombros.
      final d = arm.elbow - arm.shoulder;
      final dir = d / d.distance;
      final perp = Offset(-dir.dy, dir.dx);
      final r = upperArmR + extra + 1;
      final t = math.max(0.0, (110 + r - arm.shoulder.dy) / dir.dy);
      final pivot = arm.shoulder + dir * t;
      Offset at(double side, double back) =>
          pivot + perp * (side * 400) - dir * back;
      final corners = [at(1, 0), at(-1, 0), at(-1, 400), at(1, 400)];
      final behind = _keyed((
        #behind,
        corners[0],
        corners[1],
        corners[2],
        corners[3],
      ), () => Path()..addPolygon(corners, true));
      final trim = _combine(
        PathOperation.difference,
        behind,
        _union([
          _torso(grow: look.outer != null ? 4 : 2.5),
          _oval(Rect.fromCircle(center: pivot, radius: r)),
        ]),
      );
      limbShape = _combine(PathOperation.difference, limbShape, trim);
      sleeve = _combine(PathOperation.difference, sleeve, trim);
    }

    // Sombra del brazo sobre el cuerpo.
    _castShadow(
      _union([limbShape, sleeve, ?hand]),
      _torso(grow: 4, bottom: 352, flare: 9),
      Offset(arm.side * 2 + 1, 4),
    );
    _solid(limbShape, skin, depth: 3.5, line: _skinLine);
    _solid(sleeve, color, depth: 4);
    // Puño de la camisa o del suéter.
    if (outer == null &&
        (look.top == TopKind.shirt || look.top == TopKind.sweater)) {
      final start = Offset.lerp(arm.elbow, arm.wrist, 0.82)!;
      _solid(
        _capsulePath(start, end, wristR + extra, wristR + extra),
        _shade(color, 0.1),
        depth: 2,
      );
    }
    if (hand != null) _solid(hand, skin, depth: 3, line: _skinLine);
    if (arm.hand == _Hand.open) _openHandDetails(arm, u, handR);
  }

  /// Mano abierta con la palma hacia adelante: palma, cuatro dedos en
  /// abanico (de largos distintos) y el pulgar hacia la cabeza. [u] es la
  /// dirección del antebrazo y [r] el tamaño de la mano.
  ///
  /// Se arma en un marco local (y: hacia la punta de los dedos; x: hacia el
  /// pulgar) y luego se lleva a la muñeca.
  Path _openHand(_Arm arm, Offset u, double r) {
    final n = Offset(-u.dy, u.dx);
    // El pulgar apunta hacia el centro del cuerpo.
    final x = n * (n.dx * -arm.side >= 0 ? 1.0 : -1.0);
    final o = arm.wrist - u * 1.5;
    final matrix = Float64List.fromList([
      x.dx, x.dy, 0, 0, //
      u.dx, u.dy, 0, 0, //
      0, 0, 1, 0, //
      o.dx, o.dy, 0, 1, //
    ]);
    final parts = <Path>[
      _rrect(
        RRect.fromLTRBR(
          -0.85 * r,
          0,
          0.88 * r,
          1.6 * r,
          Radius.circular(r * 0.5),
        ),
      ),
      for (final f in _fingers(r)) _capsulePath(f.$1, f.$2, f.$3, f.$3 * 0.85),
      // Pulgar: sale de la base de la palma, abierto hacia afuera.
      _capsulePath(
        Offset(0.55 * r, 0.45 * r),
        Offset(1.35 * r, 1.2 * r),
        0.34 * r,
        0.28 * r,
      ),
    ];
    final palm = _union(parts);
    return _keyed((
      #hand,
      _shapeIds[palm],
      r,
      x,
      u,
      o,
    ), () => palm.transform(matrix));
  }

  /// Dedos de la mano abierta en el marco local de [_openHand]: base, punta
  /// y grosor, del índice (junto al pulgar) al meñique.
  List<(Offset, Offset, double)> _fingers(double r) {
    const lengths = [1.38, 1.5, 1.42, 1.12];
    return [
      for (var i = 0; i < 4; i++)
        () {
          final base = Offset((0.6 - i * 0.4) * r, 1.4 * r);
          final a = (1.5 - i) * 0.14; // Abanico: se abren hacia las puntas.
          final tip =
              base + Offset(math.sin(a), math.cos(a)) * (lengths[i] * r);
          return (base, tip, 0.22 * r);
        }(),
    ];
  }

  /// Líneas entre los dedos y pliegue de la palma de la mano abierta.
  void _openHandDetails(_Arm arm, Offset u, double r) {
    final n = Offset(-u.dy, u.dx);
    final x = n * (n.dx * -arm.side >= 0 ? 1.0 : -1.0);
    final o = arm.wrist - u * 1.5;
    Offset at(Offset p) => o + x * p.dx + u * p.dy;
    final fingers = _fingers(r);
    final line = _stroke(_skinLine, 0.9);
    for (var i = 0; i < 3; i++) {
      final a = fingers[i];
      final b = fingers[i + 1];
      final start = Offset.lerp(a.$1, b.$1, 0.5)!;
      final end = Offset.lerp(
        Offset.lerp(a.$1, a.$2, 0.45)!,
        Offset.lerp(b.$1, b.$2, 0.45)!,
        0.5,
      )!;
      c.drawLine(at(start), at(end), line);
    }
    // Pliegue de la palma junto al pulgar.
    c.drawPath(
      Path()
        ..moveTo(
          at(Offset(0.5 * r, 1.25 * r)).dx,
          at(Offset(0.5 * r, 1.25 * r)).dy,
        )
        ..quadraticBezierTo(
          at(Offset(-0.05 * r, 0.8 * r)).dx,
          at(Offset(-0.05 * r, 0.8 * r)).dy,
          at(Offset(0.1 * r, 0.25 * r)).dx,
          at(Offset(0.1 * r, 0.25 * r)).dy,
        ),
      _stroke(Color.lerp(skin, skinShadow, 0.8)!, 0.9),
    );
  }

  // -------------------------------------------------------------------- cara

  Path _face({double grow = 0, double chinDrop = 0}) {
    final rx = headRx + grow;
    final top = _headTop - grow;
    final chinY = chin + chinDrop;
    final jx = rx * jaw + 4;
    return _keyed((
      #face,
      rx,
      top,
      chinY,
      jx,
    ), () => _buildFace(rx, top, chinY, jx));
  }

  Path _buildFace(double rx, double top, double chinY, double jx) {
    return Path()
      ..moveTo(_cx, top)
      ..cubicTo(_cx + rx * 0.6, top, _cx + rx, top + 12, _cx + rx, _headMid)
      ..cubicTo(_cx + rx, _headMid + 18, _cx + jx, chinY - 3, _cx, chinY)
      ..cubicTo(
        _cx - jx,
        chinY - 3,
        _cx - rx,
        _headMid + 18,
        _cx - rx,
        _headMid,
      )
      ..cubicTo(_cx - rx, top + 12, _cx - rx * 0.6, top, _cx, top)
      ..close();
  }

  double get _eyeX => headRx * 0.42;
  static const _eyeY = 66.0;

  void _head() {
    // Orejas.
    for (final s in const [-1.0, 1.0]) {
      final center = Offset(_cx + s * (headRx - 1), 69);
      _solid(
        _oval(Rect.fromCenter(center: center, width: 10, height: 15)),
        skin,
        depth: 2.5,
        line: _skinLine,
      );
      c.drawOval(
        Rect.fromCenter(
          center: center + Offset(s * 0.5, 0),
          width: 4.5,
          height: 8,
        ),
        _blur(skinShadow, 0.8),
      );
    }
    final face = _face();
    _solid(face, skin, depth: 5, shadow: 0.16, gloss: 0.12, line: _skinLine);

    // Rubor.
    final blush = _blur(const Color(0xFFE88A8A).withValues(alpha: 0.28), 2.5);
    for (final s in const [-1.0, 1.0]) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(_cx + s * (_eyeX + 4), 79),
          width: 12,
          height: 7,
        ),
        blush,
      );
    }
    _skinMarks();

    _beard();
    _nose();
    _mouth();
    _mustache();
    for (final s in const [-1.0, 1.0]) {
      _eye(Offset(_cx + s * _eyeX, _eyeY), s);
      _brow(Offset(_cx + s * _eyeX, _eyeY - 10), s);
    }
    final hairShape = _hairShape(_hairFront);
    if (hairShape != null) {
      // Sombra del pelo sobre la frente.
      _castShadow(hairShape, face, const Offset(1, 3), alpha: 0.2);
    }
    _paintHair(front: true);
    _glasses();
  }

  /// Pelo en preparación: lo que dibujaron [_hairBack] o [_hairFront].
  _Sink h = _Sink();

  /// Recoge las formas de [build] y devuelve su silueta (o `null` si no
  /// hay pelo). Luego [_paintHair] las pinta.
  Path? _hairShape(void Function() build) {
    h = _Sink();
    build();
    if (h.fills.isEmpty) return null;
    return _keyed((
      #hair,
      _hairKey(build),
      null,
    ), () => _union([for (final parts in h.fills.values) ...parts]));
  }

  /// Todo aquello de lo que dependen las formas del pelo: si se dibuja el
  /// de atrás o el de adelante, el peinado, las medidas que usa y sus
  /// colores (las piezas se agrupan por color).
  Object _hairKey(void Function() build) => (
    build == _hairBack,
    style.hairStyle,
    headRx,
    shoulder,
    hair,
    cloth,
    skin,
  );

  /// Pinta el pelo recogido: cada color como una pieza con volumen, un brillo
  /// en la parte de arriba y los detalles encima.
  void _paintHair({required bool front}) {
    final key = _hairKey(front ? _hairFront : _hairBack);
    for (final MapEntry(key: color, value: parts) in h.fills.entries) {
      final shape = _keyed((#hair, key, color), () => _union(parts));
      _solid(shape, color, depth: 5, shadow: 0.25, gloss: 0.18);
      // Los colores salen de Paint.color, que no es idéntico al original:
      // se comparan por su valor ARGB.
      final argb = color.toARGB32();
      final isHair = argb == hair.toARGB32();
      if (!style.hairStyle.isCovering &&
          (isHair || argb == _shade(hair, 0.12).toARGB32())) {
        _hairTexture(shape, color, front: front);
      }
      if (front && isHair && !style.hairStyle.isCovering) {
        // Reflejo del pelo: un arco claro sobre la coronilla.
        c
          ..save()
          ..clipPath(shape)
          ..drawArc(
            Rect.fromCenter(
              center: const Offset(_cx - 2, 52),
              width: headRx * 1.5,
              height: 40,
            ),
            math.pi * 1.12,
            math.pi * 0.42,
            false,
            _blur(_tint(hair, 0.45).withValues(alpha: 0.55), 1.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5
              ..strokeCap = StrokeCap.round,
          )
          ..restore();
      }
    }
    for (final (path, paint) in h.details) {
      c.drawPath(path, paint);
    }
    h = _Sink();
  }

  /// Textura del pelo dentro de [shape]: mechones finos que salen de la raya
  /// o de la coronilla, o bucles si el pelo es rizado. Solo dibuja.
  void _hairTexture(Path shape, Color color, {required bool front}) {
    final hs = style.hairStyle;
    if (const {
      HairStyle.buzz,
      HairStyle.noHair,
      HairStyle.cornrows,
      HairStyle.locs,
      HairStyle.braids,
    }.contains(hs)) {
      return;
    }
    final box = shape.getBounds();
    final dark = _shade(color, 0.32).withValues(alpha: 0.5);
    final light = _tint(color, 0.35).withValues(alpha: 0.4);
    c
      ..save()
      ..clipPath(shape);
    if (hs.isCurly) {
      // Bucles: pequeños arcos repartidos, claros y oscuros.
      var row = 0;
      for (var y = box.top + 3; y < box.bottom; y += 6.5) {
        for (
          var x = box.left + (row.isEven ? 2.0 : 5.5);
          x < box.right;
          x += 7
        ) {
          final j = _jitter(x, y);
          c.drawArc(
            Rect.fromCircle(
              center: Offset(x + j * 2, y - j * 1.5),
              radius: 2.4 + j * 1.2,
            ),
            0.4 + j * 3,
            math.pi * 1.2,
            false,
            _stroke(j > 0.55 ? light : dark, 0.85),
          );
        }
        row++;
      }
    } else {
      final o = _strandOrigin(front);
      final up = front && hs == HairStyle.slickBack;
      const n = 28;
      for (var i = 0; i < n; i++) {
        final t = i / (n - 1);
        final j = _jitter(i.toDouble(), front ? 1 : 2);
        final x = box.left - 4 + (box.width + 8) * t;
        // Largos distintos: unas puntas acaban antes que otras.
        final end = up
            ? Offset(x, box.top)
            : Offset(x, box.bottom - j * box.height * 0.35);
        final d = end - o;
        final start = o + d / d.distance * 3;
        final ctrl = Offset(end.dx + d.dx * 0.35, o.dy + d.dy * 0.15);
        c.drawPath(
          Path()
            ..moveTo(start.dx, start.dy)
            ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy),
          _stroke(i.isEven ? dark : light, i.isEven ? 0.9 : 0.7),
        );
      }
    }
    c.restore();
  }

  /// De dónde salen los mechones: la raya, la coronilla o (peinado hacia
  /// atrás) la frente.
  Offset _strandOrigin(bool front) => switch (style.hairStyle) {
    HairStyle.sidePart => const Offset(_cx - 10, 28),
    HairStyle.sideSwept || HairStyle.pixie => const Offset(_cx + 12, 26),
    HairStyle.long ||
    HairStyle.wavy ||
    HairStyle.curtains ||
    HairStyle.pigtails ||
    HairStyle.layered => const Offset(_cx, 30),
    HairStyle.slickBack when front => const Offset(_cx, 74),
    _ => const Offset(_cx + 2, 14),
  };

  /// Valor fijo entre 0 y 1 que parece aleatorio (el dibujo no cambia).
  static double _jitter(double a, double b) {
    final v = math.sin(a * 12.9898 + b * 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// Contorno del ojo y su párpado superior (`null` en los ojos sonrientes,
  /// que se dibujan como un arco).
  (Path, Path)? _eyePaths(Offset o, double s) {
    if (style.eyeShape == EyeShape.smiling) return null;
    final x = o.dx;
    final y = o.dy;
    final Path shape;
    final Path lid;
    switch (style.eyeShape) {
      case EyeShape.round:
        final r = Rect.fromCenter(center: o, width: 10.5, height: 9.5);
        shape = Path()..addOval(r);
        lid = Path()..addArc(r, math.pi + 0.2, math.pi - 0.4);
      case EyeShape.narrow:
        final outer = Offset(x + s * 6, y - 1.2);
        final inner = Offset(x - s * 6, y + 0.6);
        shape = Path()
          ..moveTo(inner.dx, inner.dy)
          ..quadraticBezierTo(x, y - 4, outer.dx, outer.dy)
          ..quadraticBezierTo(x, y + 3, inner.dx, inner.dy)
          ..close();
        lid = Path()
          ..moveTo(inner.dx, inner.dy)
          ..quadraticBezierTo(x, y - 4, outer.dx, outer.dy);
      case EyeShape.hooded:
        final outer = Offset(x + s * 6, y + 0.8);
        final inner = Offset(x - s * 6, y);
        shape = Path()
          ..moveTo(inner.dx, inner.dy)
          ..quadraticBezierTo(x, y - 3.5, outer.dx, outer.dy)
          ..quadraticBezierTo(x, y + 4.5, inner.dx, inner.dy)
          ..close();
        lid = Path()
          ..moveTo(inner.dx, inner.dy)
          ..quadraticBezierTo(x, y - 3.5, outer.dx, outer.dy);
      case EyeShape.almond || EyeShape.smiling:
        final outer = Offset(x + s * 6, y - 0.6);
        final inner = Offset(x - s * 6, y + 0.4);
        shape = Path()
          ..moveTo(inner.dx, inner.dy)
          ..quadraticBezierTo(x, y - 5.5, outer.dx, outer.dy)
          ..quadraticBezierTo(x, y + 4.5, inner.dx, inner.dy)
          ..close();
        lid = Path()
          ..moveTo(inner.dx, inner.dy)
          ..quadraticBezierTo(x, y - 5.5, outer.dx, outer.dy);
    }
    return (shape, lid);
  }

  /// Párpados cerrándose ([t] de 0 a 1) sobre los ojos ya dibujados.
  void drawLids(double t) {
    if (style.glasses == Glasses.sun) return;
    _lifted(() {
      for (final s in const [-1.0, 1.0]) {
        final paths = _eyePaths(Offset(_cx + s * _eyeX, _eyeY), s);
        if (paths == null) continue;
        final (shape, _) = paths;
        final box = shape.getBounds().inflate(0.6);
        final edge = box.top + box.height * t;
        final x0 = box.left;
        final x1 = box.right;
        // Borde del párpado: arco hacia abajo, como el ojo cerrado.
        final rim = Path()
          ..moveTo(x0, edge)
          ..quadraticBezierTo(box.center.dx, edge + 2.5 * t, x1, edge);
        final lidSkin = Color.lerp(skin, skinShadow, 0.15)!;
        c
          // El párpado tapa el ojo y su contorno de arriba hasta [edge].
          ..save()
          ..clipRect(Rect.fromLTRB(x0 - 4, box.top - 5, x1 + 4, edge))
          ..drawPath(shape, _fill(lidSkin))
          ..drawPath(shape, _stroke(lidSkin, 3.4))
          ..restore()
          ..save()
          ..clipPath(shape)
          ..drawPath(Path.from(rim)..close(), _fill(lidSkin))
          ..restore()
          ..drawPath(rim, _stroke(_ink, 1.9));
      }
    });
  }

  void _eye(Offset o, double s) {
    final x = o.dx;
    final y = o.dy;
    if (style.eyeShape == EyeShape.smiling) {
      c.drawPath(
        Path()
          ..moveTo(x - 5.5, y + 1)
          ..quadraticBezierTo(x, y - 4.5, x + 5.5, y + 1),
        _stroke(_ink, 1.9),
      );
      if (style.lashes) _lashes(Offset(x + s * 5.5, y + 0.5), s);
      return;
    }
    final (shape, lid) = _eyePaths(o, s)!;
    if (style.eyeShape == EyeShape.hooded) {
      c.drawPath(
        Path()
          ..moveTo(x - s * 5, y - 4.2)
          ..quadraticBezierTo(x, y - 6.5, x + s * 6.5, y - 2.5),
        _stroke(skinShadow, 1.2),
      );
    }
    final iris = style.eyeColor.color;
    final center = Offset(x, y + 0.3);
    c
      ..drawPath(shape, _fill(const Color(0xFFE2D8D4)))
      ..save()
      ..clipPath(shape)
      // Sombra del párpado sobre el blanco del ojo.
      ..drawPath(
        shape.shift(const Offset(0, 2.2)),
        _blur(const Color(0xFFFBF8F6), 0.6),
      )
      ..drawCircle(
        center,
        3.6,
        Paint()
          ..shader = RadialGradient(
            colors: [_tint(iris, 0.25), iris, _shade(iris, 0.45)],
            stops: const [0, 0.55, 1],
          ).createShader(Rect.fromCircle(center: center, radius: 3.6)),
      )
      ..drawCircle(center, 1.7, _fill(_ink))
      ..drawCircle(Offset(x - 1.2, y - 1), 1.05, _fill(Colors.white))
      ..drawCircle(
        Offset(x + 1.3, y + 1.4),
        0.5,
        _fill(Colors.white.withValues(alpha: 0.8)),
      )
      // Sombra del párpado de arriba.
      ..drawPath(
        lid.shift(const Offset(0, 1)),
        _blur(_ink.withValues(alpha: 0.25), 1),
      )
      ..restore()
      ..drawPath(lid, _stroke(_ink, 1.9));
    if (style.lashes) _lashes(Offset(x + s * 5.8, y - 0.8), s);
  }

  void _lashes(Offset corner, double s) {
    final p = _stroke(_ink, 1.2);
    c
      ..drawLine(corner, corner + Offset(s * 2.6, -2.2), p)
      ..drawLine(
        corner + Offset(-s * 2, -1.8),
        corner + Offset(-s * 0.2, -4.4),
        p,
      );
  }

  void _brow(Offset o, double s) {
    final color = Color.lerp(hair, Colors.black, 0.3)!;
    final (double width, double peak, double outerY) = switch (style.eyebrows) {
      Eyebrows.thin => (1.3, -2.2, 1.0),
      Eyebrows.natural => (2.2, -2.2, 1.0),
      Eyebrows.arched => (1.9, -4.5, 1.5),
      Eyebrows.straight => (2.6, -0.4, 0.2),
      Eyebrows.thick => (3.6, -1.8, 1.0),
    };
    final inner = Offset(o.dx - s * 5.5, o.dy + 1);
    final outer = Offset(o.dx + s * 7, o.dy + outerY);
    c.drawPath(
      Path()
        ..moveTo(inner.dx, inner.dy)
        ..quadraticBezierTo(o.dx + s * 1.5, o.dy + peak, outer.dx, outer.dy),
      _stroke(color, width),
    );
  }

  void _nose() {
    final p = _stroke(skinShadow, 1.6);
    const x = _cx;
    switch (style.nose) {
      case NoseShape.small:
        c.drawPath(
          Path()
            ..moveTo(x - 2.5, 78.5)
            ..quadraticBezierTo(x, 80.5, x + 2.5, 78.5),
          p,
        );
      case NoseShape.medium:
        c.drawPath(
          Path()
            ..moveTo(x + 1.5, 70)
            ..quadraticBezierTo(x + 4.5, 78, x + 1.5, 80.5)
            ..quadraticBezierTo(x - 1, 81.5, x - 3, 80),
          p,
        );
      case NoseShape.wide:
        c.drawPath(
          Path()
            ..moveTo(x - 5, 77.5)
            ..quadraticBezierTo(x - 7, 81.5, x - 3, 81.5)
            ..quadraticBezierTo(x, 83, x + 3, 81.5)
            ..quadraticBezierTo(x + 7, 81.5, x + 5, 77.5),
          p,
        );
      case NoseShape.long:
        c.drawPath(
          Path()
            ..moveTo(x + 1, 66)
            ..quadraticBezierTo(x + 5, 79, x + 1.5, 82)
            ..quadraticBezierTo(x - 1, 83, x - 3, 81.5),
          p,
        );
    }
  }

  Color get _lipColor =>
      style.lips.color ?? Color.lerp(skinShadow, const Color(0xFFA54848), 0.4)!;

  void _mouth() {
    final lip = _lipColor;
    final dark = _shade(lip, 0.35);
    const x = _cx;
    const y = 87.5;
    final colored = style.lips != LipColor.natural;
    if (_facialHair == FacialHair.beard ||
        _facialHair == FacialHair.longBeard) {
      c.drawOval(
        Rect.fromCenter(center: const Offset(x, y + 1), width: 15, height: 8),
        _fill(Color.lerp(skin, lip, 0.35)!),
      );
    }
    switch (style.mouth) {
      case MouthShape.smile:
        if (colored) {
          c.drawPath(
            Path()
              ..moveTo(x - 6, y - 1)
              ..quadraticBezierTo(x, y + 6, x + 6, y - 1)
              ..quadraticBezierTo(x, y + 2, x - 6, y - 1)
              ..close(),
            _fill(lip),
          );
        }
        c.drawPath(
          Path()
            ..moveTo(x - 6, y - 1)
            ..quadraticBezierTo(x, y + 4, x + 6, y - 1),
          _stroke(dark, 1.8),
        );
      case MouthShape.grin:
        final shape = Path()
          ..moveTo(x - 7, y - 1.5)
          ..quadraticBezierTo(x, y, x + 7, y - 1.5)
          ..quadraticBezierTo(x, y + 9, x - 7, y - 1.5)
          ..close();
        c
          ..drawPath(shape, _fill(const Color(0xFF5A1F28)))
          ..save()
          ..clipPath(shape)
          ..drawRect(
            Rect.fromLTRB(x - 8, y - 3, x + 8, y + 1.6),
            _fill(Colors.white),
          )
          ..drawOval(
            Rect.fromCenter(center: Offset(x, y + 6), width: 8, height: 5),
            _fill(const Color(0xFFE07A85)),
          )
          ..restore()
          ..drawPath(shape, _stroke(colored ? lip : dark, colored ? 1.8 : 1.2));
      case MouthShape.neutral:
        if (colored) {
          c.drawOval(
            Rect.fromCenter(center: Offset(x, y + 1.5), width: 10, height: 4),
            _fill(lip),
          );
        }
        c.drawPath(
          Path()
            ..moveTo(x - 5, y)
            ..quadraticBezierTo(x, y + 0.8, x + 5, y),
          _stroke(dark, 1.7),
        );
      case MouthShape.full:
        final fill = _fill(colored ? lip : Color.lerp(skin, lip, 0.75)!);
        c
          ..drawPath(
            Path()
              ..moveTo(x - 6.5, y)
              ..quadraticBezierTo(x - 3.5, y - 3.4, x, y - 1.8)
              ..quadraticBezierTo(x + 3.5, y - 3.4, x + 6.5, y)
              ..quadraticBezierTo(x, y + 1, x - 6.5, y)
              ..close(),
            fill,
          )
          ..drawPath(
            Path()
              ..moveTo(x - 6, y + 0.3)
              ..quadraticBezierTo(x, y + 7, x + 6, y + 0.3)
              ..quadraticBezierTo(x, y + 1.3, x - 6, y + 0.3)
              ..close(),
            _fill(_tint(colored ? lip : Color.lerp(skin, lip, 0.75)!, 0.08)),
          )
          ..drawPath(
            Path()
              ..moveTo(x - 6.5, y)
              ..quadraticBezierTo(x, y + 1.4, x + 6.5, y),
            _stroke(dark, 1),
          );
      case MouthShape.thin:
        c.drawLine(
          const Offset(x - 5.5, y),
          const Offset(x + 5.5, y),
          _stroke(colored ? lip : dark, colored ? 2 : 1.4),
        );
    }
  }

  void _skinMarks() {
    final marks = style.marks;
    final dot = _fill(Color.lerp(skinShadow, Colors.black, 0.25)!);
    if (marks == SkinMarks.freckles || marks == SkinMarks.both) {
      final freckle = _fill(
        Color.lerp(
          skinShadow,
          const Color(0xFF8A4B2A),
          0.4,
        )!.withValues(alpha: 0.75),
      );
      for (final s in const [-1.0, 1.0]) {
        for (final (dx, dy) in const [
          (9.0, 74.0),
          (13.0, 76.5),
          (17.0, 74.5),
          (11.0, 79.0),
          (15.5, 80.0),
          (5.5, 76.0),
        ]) {
          c.drawCircle(Offset(_cx + s * dx, dy), 1.15, freckle);
        }
      }
    }
    if (marks == SkinMarks.mole || marks == SkinMarks.both) {
      c.drawCircle(const Offset(_cx + 10, 85), 1.7, dot);
    }
  }

  void _beard() {
    switch (_facialHair) {
      case FacialHair.stubble || FacialHair.beard || FacialHair.longBeard:
        final full = _facialHair != FacialHair.stubble;
        final long = _facialHair == FacialHair.longBeard;
        final rx = headRx;
        final area = _keyed(
          (#beard, rx),
          () => Path()
            ..moveTo(_cx - rx - 3, 60)
            ..quadraticBezierTo(_cx - rx + 3, 79, _cx - 12, 80)
            ..quadraticBezierTo(_cx, 77, _cx + 12, 80)
            ..quadraticBezierTo(_cx + rx - 3, 79, _cx + rx + 3, 60)
            ..lineTo(_cx + rx + 3, 140)
            ..lineTo(_cx - rx - 3, 140)
            ..close(),
        );
        if (full) {
          _solid(
            _combine(
              PathOperation.intersect,
              area,
              _face(grow: 1, chinDrop: long ? 22 : 5),
            ),
            hair,
            depth: 5,
            shadow: 0.25,
            gloss: 0.12,
          );
        } else {
          c
            ..save()
            ..clipPath(_face())
            ..drawPath(area, _blur(hair.withValues(alpha: 0.22), 1.5))
            ..restore();
        }
      case FacialHair.goatee:
        c.drawOval(
          Rect.fromCenter(
            center: const Offset(_cx, 93.5),
            width: 11,
            height: 6.5,
          ),
          _fill(hair),
        );
      case FacialHair.sideburns:
        for (final s in const [-1.0, 1.0]) {
          c.drawPath(
            Path()
              ..moveTo(_cx + s * (headRx + 0.5), 56)
              ..lineTo(_cx + s * (headRx - 4.5), 56)
              ..lineTo(_cx + s * (headRx - 5), 80)
              ..quadraticBezierTo(
                _cx + s * (headRx - 1),
                84,
                _cx + s * (headRx + 0.5),
                74,
              )
              ..close(),
            _fill(hair),
          );
        }
      case FacialHair.none || FacialHair.mustache:
        break;
    }
  }

  void _mustache() {
    if (const {
      FacialHair.none,
      FacialHair.stubble,
      FacialHair.sideburns,
    }.contains(_facialHair)) {
      return;
    }
    final paint = _fill(hair);
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(_cx, 82.8)
          ..quadraticBezierTo(_cx + s * 4.5, 81.2, _cx + s * 8.5, 85.5)
          ..quadraticBezierTo(_cx + s * 4.5, 85.6, _cx, 85.2)
          ..close(),
        paint,
      );
    }
    if (_facialHair == FacialHair.goatee) {
      final line = _stroke(hair, 2.2);
      for (final s in const [-1.0, 1.0]) {
        c.drawLine(Offset(_cx + s * 8, 86), Offset(_cx + s * 4.5, 92), line);
      }
    }
  }

  void _glasses() {
    if (style.glasses == Glasses.none) return;
    final frame = _stroke(_ink, 1.6);
    final ex = _eyeX;
    for (final s in const [-1.0, 1.0]) {
      final center = Offset(_cx + s * ex, _eyeY);
      final lens = switch (style.glasses) {
        Glasses.round => RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: 15, height: 15),
          const Radius.circular(7.5),
        ),
        Glasses.catEye => RRect.fromRectAndCorners(
          Rect.fromCenter(center: center, width: 16.5, height: 11),
          topLeft: Radius.circular(s < 0 ? 1 : 5),
          topRight: Radius.circular(s < 0 ? 5 : 1),
          bottomLeft: const Radius.circular(6),
          bottomRight: const Radius.circular(6),
        ),
        _ => RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: 16, height: 11.5),
          Radius.circular(style.glasses == Glasses.sun ? 4.5 : 2.5),
        ),
      };
      if (style.glasses == Glasses.sun) {
        c.drawRRect(lens, _fill(_ink.withValues(alpha: 0.88)));
      } else {
        c.drawRRect(lens, _fill(Colors.white.withValues(alpha: 0.12)));
      }
      c
        ..drawRRect(lens, frame)
        ..drawLine(
          Offset(_cx + s * (ex + lens.width / 2), _eyeY - 1),
          Offset(_cx + s * (headRx - 0.5), _eyeY - 3),
          frame,
        );
    }
    c.drawPath(
      Path()
        ..moveTo(_cx - ex + 8, _eyeY - 1)
        ..quadraticBezierTo(_cx, _eyeY - 4, _cx + ex - 8, _eyeY - 1),
      frame,
    );
  }

  // -------------------------------------------------------------------- pelo

  /// Casquete de pelo sobre la cabeza, con la línea de nacimiento en
  /// [hairline] (al centro) y patillas hasta [side].
  Path _cap({
    double lift = 0,
    double hairline = 45,
    double side = 62,
    double out = 2.5,
  }) {
    final rx = headRx;
    final top = 27 - lift;
    return Path()
      ..moveTo(_cx - rx - out, side + 5)
      ..cubicTo(_cx - rx - out - 1, top + 13, _cx - rx * 0.55, top, _cx, top)
      ..cubicTo(
        _cx + rx * 0.55,
        top,
        _cx + rx + out + 1,
        top + 13,
        _cx + rx + out,
        side + 5,
      )
      ..lineTo(_cx + rx - 1.5, side + 5)
      ..lineTo(_cx + rx - 1.5, side)
      ..quadraticBezierTo(_cx + rx * 0.55, hairline - 4, _cx, hairline)
      ..quadraticBezierTo(_cx - rx * 0.55, hairline - 4, _cx - rx + 1.5, side)
      ..lineTo(_cx - rx + 1.5, side + 5)
      ..close();
  }

  /// Casquete con raya al medio, que deja la frente descubierta.
  Path _partedCap({double out = 4, double side = 74}) {
    final rx = headRx;
    return Path()
      ..moveTo(_cx - rx - out, side)
      ..cubicTo(_cx - rx - out - 1, 38, _cx - rx * 0.55, 26, _cx, 26)
      ..cubicTo(
        _cx + rx * 0.55,
        26,
        _cx + rx + out + 1,
        38,
        _cx + rx + out,
        side,
      )
      ..lineTo(_cx + rx - 1.5, side)
      ..quadraticBezierTo(_cx + rx * 0.7, 38, _cx + 1, 33)
      ..lineTo(_cx - 1, 33)
      ..quadraticBezierTo(_cx - rx * 0.7, 38, _cx - rx + 1.5, side)
      ..close();
  }

  /// Mechones largos que caen delante de los hombros.
  void _locks(double length, Paint paint, {bool wavy = false}) {
    final rx = headRx;
    for (final s in const [-1.0, 1.0]) {
      final p = Path()..moveTo(_cx + s * (rx - 1.5), 50);
      if (wavy) {
        p.cubicTo(
          _cx + s * (rx + 12),
          62,
          _cx + s * (rx + 6),
          92,
          _cx + s * (rx + 13),
          110,
        );
        p.cubicTo(
          _cx + s * (rx + 18),
          128,
          _cx + s * (rx + 8),
          140,
          _cx + s * (rx + 12),
          length,
        );
      } else {
        p.cubicTo(
          _cx + s * (rx + 9),
          62,
          _cx + s * (rx + 12),
          120,
          _cx + s * (rx + 10),
          length,
        );
      }
      p
        ..lineTo(_cx + s * (rx - 2), length - 8)
        ..cubicTo(
          _cx + s * (rx + 1),
          120,
          _cx + s * (rx - 1),
          90,
          _cx + s * (rx - 3.5),
          72,
        )
        ..close();
      h.drawPath(p, paint);
    }
  }

  /// Bucles alrededor de la cabeza (rizado y afro).
  void _curls(double rx, double ry, double cy, double r, Paint paint) {
    for (var i = 0; i <= 14; i++) {
      final t = math.pi + math.pi * i / 14;
      h.drawCircle(
        Offset(_cx + rx * math.cos(t), cy + ry * math.sin(t)),
        r,
        paint,
      );
    }
  }

  void _hairBack() {
    final paint = _fill(_shade(hair, 0.12));
    final rx = headRx;
    switch (style.hairStyle) {
      case HairStyle.long || HairStyle.sideSwept:
        h.drawRRect(
          RRect.fromLTRBAndCorners(
            _cx - rx - 8,
            36,
            _cx + rx + 8,
            166,
            topLeft: const Radius.circular(30),
            topRight: const Radius.circular(30),
            bottomLeft: const Radius.circular(14),
            bottomRight: const Radius.circular(14),
          ),
          paint,
        );
      case HairStyle.wavy:
        final p = Path()..moveTo(_cx - rx - 10, 60);
        p.cubicTo(_cx - rx - 12, 20, _cx + rx + 12, 20, _cx + rx + 10, 60);
        for (var y = 60.0; y < 150; y += 18) {
          p.quadraticBezierTo(_cx + rx + 17, y + 9, _cx + rx + 11, y + 18);
        }
        p.quadraticBezierTo(_cx, 168, _cx - rx - 11, 150);
        for (var y = 150.0; y > 60; y -= 18) {
          p.quadraticBezierTo(_cx - rx - 17, y - 9, _cx - rx - 11, y - 18);
        }
        h.drawPath(p..close(), paint);
      case HairStyle.bob:
        h.drawRRect(
          RRect.fromLTRBAndCorners(
            _cx - rx - 9,
            34,
            _cx + rx + 9,
            100,
            topLeft: const Radius.circular(30),
            topRight: const Radius.circular(30),
            bottomLeft: const Radius.circular(8),
            bottomRight: const Radius.circular(8),
          ),
          paint,
        );
      case HairStyle.pony:
        h.drawPath(
          Path()
            ..moveTo(_cx + rx - 4, 40)
            ..cubicTo(_cx + rx + 24, 44, _cx + rx + 20, 100, _cx + rx + 6, 130)
            ..cubicTo(_cx + rx + 11, 96, _cx + rx + 6, 66, _cx + rx - 8, 58)
            ..close(),
          paint,
        );
      case HairStyle.bun:
        h.drawCircle(const Offset(_cx, 24), 13, paint);
      case HairStyle.manBun:
        h.drawCircle(const Offset(_cx, 19), 9.5, paint);
      case HairStyle.halfUp:
        h
          ..drawRRect(
            RRect.fromLTRBAndCorners(
              _cx - rx - 8,
              36,
              _cx + rx + 8,
              150,
              topLeft: const Radius.circular(30),
              topRight: const Radius.circular(30),
              bottomLeft: const Radius.circular(14),
              bottomRight: const Radius.circular(14),
            ),
            paint,
          )
          ..drawCircle(const Offset(_cx, 25), 8.5, paint);
      case HairStyle.layered:
        // Puntas desfiladas.
        final w = rx + 11;
        final p = Path()
          ..moveTo(_cx - w + 2, 62)
          ..cubicTo(_cx - w, 22, _cx + w, 22, _cx + w - 2, 62)
          ..lineTo(_cx + w, 126);
        for (var i = 1; i <= 8; i++) {
          p.lineTo(_cx + w - i * w / 4, i.isOdd ? 138.0 : 126.0);
        }
        p.close();
        h.drawPath(p, paint);
      case HairStyle.highPony:
        h.drawPath(
          Path()
            ..moveTo(_cx - 4, 18)
            ..cubicTo(_cx + rx + 30, 8, _cx + rx + 26, 90, _cx + rx + 10, 128)
            ..cubicTo(_cx + rx + 13, 84, _cx + rx + 12, 34, _cx + 6, 26)
            ..close(),
          paint,
        );
      case HairStyle.longCurly:
        h.drawRRect(
          RRect.fromLTRBAndCorners(
            _cx - rx - 12,
            34,
            _cx + rx + 12,
            146,
            topLeft: const Radius.circular(32),
            topRight: const Radius.circular(32),
            bottomLeft: const Radius.circular(16),
            bottomRight: const Radius.circular(16),
          ),
          paint,
        );
        for (var y = 56.0; y <= 146; y += 15) {
          h
            ..drawCircle(Offset(_cx - rx - 12, y), 8.5, paint)
            ..drawCircle(Offset(_cx + rx + 12, y), 8.5, paint);
        }
        for (var i = -2; i <= 2; i++) {
          h.drawCircle(Offset(_cx + i * (rx + 12) / 2, 148), 8.5, paint);
        }
      case HairStyle.curly:
        _curls(rx + 6, 36, 62, 9.5, paint);
        for (final y in const [70.0, 82.0, 94.0]) {
          h
            ..drawCircle(Offset(_cx - rx - 5, y), 8.5, paint)
            ..drawCircle(Offset(_cx + rx + 5, y), 8.5, paint);
        }
      case HairStyle.afro:
        h.drawCircle(const Offset(_cx, 56), rx + 22, paint);
        _curls(rx + 22, rx + 22, 56, 9, paint);
      case HairStyle.hijab:
        // La tela por detrás llega a los hombros.
        h.drawPath(
          _mirrored(Offset(rx + 8, 60), [
            [
              Offset(rx + 8, 90),
              Offset(shoulder - 2, 108),
              Offset(shoulder, 124),
            ],
          ]),
          _fill(_shade(cloth, 0.12)),
        );
      case HairStyle.bangs:
        h.drawRRect(
          RRect.fromLTRBAndCorners(
            _cx - rx - 8,
            36,
            _cx + rx + 8,
            140,
            topLeft: const Radius.circular(30),
            topRight: const Radius.circular(30),
            bottomLeft: const Radius.circular(10),
            bottomRight: const Radius.circular(10),
          ),
          paint,
        );
      case HairStyle.curtains:
        h.drawRRect(
          RRect.fromLTRBAndCorners(
            _cx - rx - 5,
            34,
            _cx + rx + 5,
            84,
            topLeft: const Radius.circular(28),
            topRight: const Radius.circular(28),
            bottomLeft: const Radius.circular(8),
            bottomRight: const Radius.circular(8),
          ),
          paint,
        );
      case HairStyle.pigtails:
        for (final s in const [-1.0, 1.0]) {
          h.drawPath(
            Path()
              ..moveTo(_cx + s * (rx - 2), 44)
              ..cubicTo(
                _cx + s * (rx + 22),
                40,
                _cx + s * (rx + 24),
                96,
                _cx + s * (rx + 12),
                118,
              )
              ..cubicTo(
                _cx + s * (rx + 14),
                90,
                _cx + s * (rx + 8),
                66,
                _cx + s * (rx - 4),
                58,
              )
              ..close(),
            paint,
          );
        }
      case HairStyle.locs:
        for (var i = -5; i <= 5; i++) {
          final t = i / 5;
          final top = Offset(_cx + t * (rx + 4), 40 + t * t * 14);
          final end = Offset(_cx + t * (rx + 14), 150 - t.abs() * 10);
          h.capsule(top, end, 4.6, 4, paint);
        }
      case HairStyle.short ||
          HairStyle.buzz ||
          HairStyle.quiff ||
          HairStyle.sidePart ||
          HairStyle.noHair ||
          HairStyle.braids ||
          HairStyle.turban ||
          HairStyle.mohawk ||
          HairStyle.shortCurly ||
          HairStyle.fade ||
          HairStyle.spiky ||
          HairStyle.slickBack ||
          HairStyle.pixie ||
          HairStyle.cornrows:
        break;
    }
  }

  void _hairFront() {
    final paint = _fill(hair);
    final rx = headRx;
    switch (style.hairStyle) {
      case HairStyle.short:
        h.drawPath(_cap(), paint);
      case HairStyle.shortCurly:
        h.drawPath(_cap(hairline: 44, side: 60, out: 3), paint);
        for (var i = 0; i <= 8; i++) {
          final t = math.pi + math.pi * i / 8;
          h.drawCircle(
            Offset(_cx + (rx + 1) * math.cos(t), 58 + 30 * math.sin(t)),
            5.5,
            paint,
          );
        }
        for (var i = -2; i <= 2; i++) {
          h.drawCircle(
            Offset(_cx + i * rx * 0.3, 44 + i * i * 1.5),
            4.5,
            paint,
          );
        }
      case HairStyle.mohawk:
        h
          ..drawPath(
            _cap(lift: -3, hairline: 42, side: 60, out: 0.5),
            _fill(Color.lerp(hair, skin, 0.55)!),
          )
          ..drawPath(
            Path()
              ..moveTo(_cx - 7, 48)
              ..quadraticBezierTo(_cx - 9, 20, _cx - 2, 6)
              ..quadraticBezierTo(_cx + 6, 16, _cx + 8, 30)
              ..quadraticBezierTo(_cx + 7, 40, _cx + 7, 48)
              ..quadraticBezierTo(_cx, 44, _cx - 7, 48)
              ..close(),
            paint,
          );
      case HairStyle.curtains:
        h.drawPath(_partedCap(out: 4, side: 70), paint);
        for (final s in const [-1.0, 1.0]) {
          h.drawPath(
            Path()
              ..moveTo(_cx + s * 1, 34)
              ..quadraticBezierTo(
                _cx + s * (rx * 0.5),
                38,
                _cx + s * (rx - 2),
                62,
              )
              ..lineTo(_cx + s * (rx + 4), 64)
              ..lineTo(_cx + s * (rx + 4), 50)
              ..quadraticBezierTo(_cx + s * (rx * 0.6), 30, _cx + s * 1, 30)
              ..close(),
            paint,
          );
        }
      case HairStyle.bangs:
        h.drawPath(_cap(hairline: 51, side: 76, out: 6), paint);
        h.drawLine(
          Offset(_cx - rx * 0.7, 49),
          Offset(_cx + rx * 0.7, 49),
          _stroke(_shade(hair, 0.18), 1),
        );
        _locks(138, paint);
      case HairStyle.pigtails:
        h
          ..drawPath(_partedCap(out: 2, side: 62), paint)
          ..drawCircle(Offset(_cx - rx + 1, 47), 3.5, _fill(_shade(hair, 0.3)))
          ..drawCircle(Offset(_cx + rx - 1, 47), 3.5, _fill(_shade(hair, 0.3)));
      case HairStyle.locs:
        h.drawPath(_cap(hairline: 44, side: 62, out: 4), paint);
        for (final s in const [-1.0, 1.0]) {
          for (final dx in const [0.0, 6.0]) {
            h.capsule(
              Offset(_cx + s * (rx - 2 + dx), 56),
              Offset(_cx + s * (rx + 4 + dx), 140 - dx),
              4.2,
              3.8,
              paint,
            );
          }
        }
      case HairStyle.buzz:
        h.drawPath(
          _cap(lift: -3, hairline: 42, side: 60, out: 0.5),
          _fill(Color.lerp(hair, skin, 0.35)!),
        );
      case HairStyle.fade:
        // Lados casi al ras y volumen arriba.
        h
          ..drawPath(
            _cap(lift: -2, hairline: 43, side: 60, out: 0.8),
            _fill(Color.lerp(hair, skin, 0.5)!),
          )
          ..drawPath(_cap(lift: 1, hairline: 43, side: 48, out: 1.5), paint);
      case HairStyle.spiky:
        h.drawPath(_cap(lift: 1, hairline: 44), paint);
        for (var i = -3; i <= 3; i++) {
          final a = -math.pi / 2 + i * 0.32;
          final dir = Offset(math.cos(a), math.sin(a));
          final n = Offset(-dir.dy, dir.dx);
          final base = Offset(_cx + dir.dx * rx * 0.95, 49 + dir.dy * 22);
          final tip = base + dir * 13 + Offset(i * 1.5, 0);
          final l = base + n * 6;
          final r = base - n * 6;
          h.drawPath(
            Path()
              ..moveTo(l.dx, l.dy)
              ..lineTo(tip.dx, tip.dy)
              ..lineTo(r.dx, r.dy)
              ..close(),
            paint,
          );
        }
      case HairStyle.slickBack:
        h.drawPath(_cap(lift: 4, hairline: 40, side: 60, out: 2), paint);
      case HairStyle.pixie:
        h
          ..drawPath(_cap(hairline: 44, side: 68, out: 2.5), paint)
          // Flequillo corto y desigual, peinado hacia un lado.
          ..drawPath(
            Path()
              ..moveTo(_cx + rx + 2, 46)
              ..quadraticBezierTo(_cx + 4, 28, _cx - rx - 2, 50)
              ..lineTo(_cx - rx + 4, 60)
              ..lineTo(_cx - rx * 0.45, 52)
              ..lineTo(_cx - rx * 0.25, 58)
              ..lineTo(_cx, 50)
              ..lineTo(_cx + rx * 0.2, 54)
              ..quadraticBezierTo(_cx + rx * 0.6, 46, _cx + rx - 1, 56)
              ..close(),
            paint,
          );
      case HairStyle.manBun:
        h
          ..drawPath(_cap(lift: -1, hairline: 43, side: 60, out: 1), paint)
          ..drawLine(
            const Offset(_cx - 6, 27.5),
            const Offset(_cx + 6, 27.5),
            _stroke(_shade(hair, 0.3), 2.5),
          );
      case HairStyle.layered:
        h.drawPath(_partedCap(out: 5, side: 72), paint);
        _locks(128, paint);
      case HairStyle.sideSwept:
        h
          ..drawPath(_cap(hairline: 46, side: 70, out: 5), paint)
          ..drawPath(
            Path()
              ..moveTo(_cx + 12, 26)
              ..quadraticBezierTo(_cx - 6, 40, _cx - rx + 1, 62)
              ..lineTo(_cx - rx - 7, 66)
              ..quadraticBezierTo(_cx - rx - 6, 26, _cx + 12, 22)
              ..close(),
            paint,
          );
        _locks(156, paint);
      case HairStyle.halfUp:
        h.drawPath(_cap(hairline: 43, side: 66, out: 3), paint);
        _locks(146, paint);
      case HairStyle.highPony:
        h
          ..drawPath(_cap(hairline: 42, side: 62, out: 1.5), paint)
          ..drawOval(
            Rect.fromCenter(
              center: const Offset(_cx + 2, 23),
              width: 11,
              height: 6,
            ),
            _fill(_shade(hair, 0.3)),
          );
      case HairStyle.longCurly:
        h.drawPath(_partedCap(out: 6, side: 74), paint);
        for (final s in const [-1.0, 1.0]) {
          var k = 0;
          for (var y = 58.0; y <= 148; y += 13) {
            h.drawCircle(
              Offset(_cx + s * (rx + 5 + (k.isOdd ? 3 : 0)), y),
              7.5,
              paint,
            );
            k++;
          }
        }
      case HairStyle.cornrows:
        // Cuero cabelludo y trenzas pegadas de la frente a la coronilla.
        h.drawPath(
          _cap(hairline: 44, side: 62, out: 1),
          _fill(Color.lerp(hair, skin, 0.3)!),
        );
        for (var k = -3; k <= 3; k++) {
          final from = Offset(_cx + k * 7.0, 46 + k * k * 1.1);
          final to = Offset(_cx + k * 4.6, 28);
          for (var i = 0; i < 6; i++) {
            h.drawOval(
              Rect.fromCenter(
                center: Offset.lerp(from, to, i / 5)!,
                width: 4.6,
                height: 5,
              ),
              i.isEven ? paint : _fill(_shade(hair, 0.15)),
            );
          }
        }
      case HairStyle.quiff:
        h
          ..drawPath(_cap(lift: 1, hairline: 44), paint)
          ..drawOval(
            Rect.fromCenter(
              center: const Offset(_cx + 4, 28),
              width: rx * 1.6,
              height: 20,
            ),
            paint,
          );
      case HairStyle.sidePart:
        h
          ..drawPath(_cap(hairline: 46), paint)
          ..drawPath(
            Path()
              ..moveTo(_cx - rx + 2, 54)
              ..quadraticBezierTo(_cx - 6, 36, _cx + rx + 1, 50)
              ..lineTo(_cx + rx + 2, 40)
              ..quadraticBezierTo(_cx, 22, _cx - rx - 2, 44)
              ..close(),
            paint,
          )
          ..drawLine(
            const Offset(_cx - 9, 29),
            const Offset(_cx - 12, 37),
            _stroke(_shade(hair, 0.25), 1.2),
          );
      case HairStyle.noHair:
        h.drawOval(
          Rect.fromCenter(
            center: const Offset(_cx - 7, 41),
            width: 9,
            height: 4,
          ),
          _fill(Colors.white.withValues(alpha: 0.18)),
        );
      case HairStyle.bob:
        h.drawPath(_cap(hairline: 50, side: 70, out: 7), paint);
        h.drawPath(
          Path()
            ..moveTo(_cx + rx * 0.9, 50)
            ..quadraticBezierTo(_cx - 2, 36, _cx - rx - 4, 58)
            ..lineTo(_cx - rx - 6, 40)
            ..quadraticBezierTo(_cx, 18, _cx + rx + 4, 44)
            ..close(),
          paint,
        );
        for (final s in const [-1.0, 1.0]) {
          h.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(s < 0 ? _cx - rx - 9 : _cx + rx - 2, 50, 11, 50),
              const Radius.circular(5),
            ),
            paint,
          );
        }
      case HairStyle.long:
        h.drawPath(_partedCap(), paint);
        _locks(160, paint);
      case HairStyle.wavy:
        h.drawPath(_partedCap(out: 6), paint);
        _locks(152, paint, wavy: true);
      case HairStyle.pony:
        h
          ..drawPath(_cap(hairline: 42, out: 1.5), paint)
          ..drawCircle(Offset(_cx + rx - 1, 44), 3.5, _fill(_shade(hair, 0.3)));
      case HairStyle.bun:
        h
          ..drawPath(_cap(hairline: 42, out: 1.5), paint)
          ..drawLine(
            const Offset(_cx - 8, 30),
            const Offset(_cx + 8, 30),
            _stroke(_shade(hair, 0.3), 2.5),
          );
      case HairStyle.braids:
        h.drawPath(_partedCap(out: 2, side: 70), paint);
        for (final s in const [-1.0, 1.0]) {
          for (var i = 0; i < 9; i++) {
            final y = 80.0 + i * 11;
            h.drawOval(
              Rect.fromCenter(
                center: Offset(_cx + s * (rx + 3 + (i.isEven ? 1 : -1)), y),
                width: 11,
                height: 14,
              ),
              i.isEven ? paint : _fill(_shade(hair, 0.1)),
            );
          }
          h.drawCircle(
            Offset(_cx + s * (rx + 3), 80 + 9 * 11 - 2),
            3,
            _fill(_shade(hair, 0.35)),
          );
        }
      case HairStyle.curly || HairStyle.afro:
        final afro = style.hairStyle == HairStyle.afro;
        h.drawPath(_cap(hairline: 44, side: 60, out: afro ? 5 : 3), paint);
        for (var i = -3; i <= 3; i++) {
          final dx = i / 3.5;
          h.drawCircle(
            Offset(_cx + dx * rx * 0.85, 44 + dx * dx * 12),
            5.5,
            paint,
          );
        }
      case HairStyle.hijab:
        final fabric = Path()
          ..fillType = PathFillType.evenOdd
          ..moveTo(_cx, 24)
          ..cubicTo(_cx + rx * 0.7, 24, _cx + rx + 8, 38, _cx + rx + 8, 62)
          ..cubicTo(
            _cx + rx + 8,
            86,
            _cx + shoulder - 6,
            106,
            _cx + shoulder,
            124,
          )
          ..quadraticBezierTo(_cx, 136, _cx - shoulder, 124)
          ..cubicTo(_cx - shoulder + 6, 106, _cx - rx - 8, 86, _cx - rx - 8, 62)
          ..cubicTo(_cx - rx - 8, 38, _cx - rx * 0.7, 24, _cx, 24)
          ..close()
          ..addOval(
            Rect.fromCenter(
              center: const Offset(_cx, 67),
              width: (rx - 2) * 2,
              height: 57,
            ),
          );
        h
          ..drawPath(fabric, _fill(cloth))
          ..drawPath(
            Path()
              ..moveTo(_cx - rx + 2, 104)
              ..quadraticBezierTo(_cx, 116, _cx + rx + 6, 100),
            _stroke(_shade(cloth, 0.15), 1.5),
          );
      case HairStyle.turban:
        final fabric = _fill(cloth);
        h.drawPath(
          Path()
            ..moveTo(_cx - rx - 3, 58)
            ..cubicTo(_cx - rx - 5, 30, _cx - rx * 0.6, 14, _cx, 14)
            ..cubicTo(_cx + rx * 0.6, 14, _cx + rx + 5, 30, _cx + rx + 3, 58)
            ..quadraticBezierTo(_cx, 38, _cx - rx - 3, 58)
            ..close(),
          fabric,
        );
        final fold = _stroke(_shade(cloth, 0.18), 1.5);
        h
          ..drawPath(
            Path()
              ..moveTo(_cx - rx, 50)
              ..quadraticBezierTo(_cx, 26, _cx + rx - 2, 34),
            fold,
          )
          ..drawPath(
            Path()
              ..moveTo(_cx - rx + 6, 34)
              ..quadraticBezierTo(_cx + 6, 20, _cx + rx, 48),
            fold,
          );
    }
  }
}
