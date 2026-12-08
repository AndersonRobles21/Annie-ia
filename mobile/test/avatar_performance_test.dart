import 'dart:ui' as ui;

import 'package:annie_mobile/features/avatar/domain/avatar_look.dart';
import 'package:annie_mobile/features/avatar/domain/avatar_style.dart';
import 'package:annie_mobile/features/avatar/presentation/avatar_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Apariencias variadas: cuerpos, peinados, rasgos y accesorios distintos.
const avatarTestStyles = [
  AvatarStyle(),
  AvatarStyle(
    gender: AvatarGender.female,
    build: BodyBuild.plus,
    hairStyle: HairStyle.braids,
    hairColor: HairColor.auburn,
    lashes: true,
    lips: LipColor.red,
    glasses: Glasses.catEye,
  ),
  AvatarStyle(
    gender: AvatarGender.male,
    build: BodyBuild.athletic,
    height: BodyHeight.tall,
    hairStyle: HairStyle.afro,
    facialHair: FacialHair.beard,
    marks: SkinMarks.freckles,
  ),
  AvatarStyle(
    gender: AvatarGender.female,
    build: BodyBuild.slim,
    height: BodyHeight.short,
    hairStyle: HairStyle.curly,
    eyeShape: EyeShape.round,
  ),
];

/// Outfits que cubren todos los tipos de prenda que dibuja el avatar.
const avatarTestLooks = [
  AvatarLook.empty,
  AvatarLook(
    top: TopKind.shirt,
    topColor: Color(0xFF8FB3D9),
    bottom: BottomKind.jeans,
    bottomColor: Color(0xFF34507A),
    outer: OuterKind.blazer,
    outerColor: Color(0xFF2E2E38),
    shoes: ShoeKind.sneakers,
    shoesColor: Color(0xFFF2F2F2),
    bagColor: Color(0xFF9A5B33),
  ),
  AvatarLook(
    top: TopKind.dress,
    topColor: Color(0xFFD9727F),
    bottom: BottomKind.dress,
    bottomColor: Color(0xFFD9727F),
    outer: OuterKind.coat,
    outerColor: Color(0xFFB89A74),
    shoes: ShoeKind.boots,
    shoesColor: Color(0xFF3A2414),
    scarfColor: Color(0xFFE6DAB8),
  ),
  AvatarLook(
    top: TopKind.sweater,
    topColor: Color(0xFF3F8A6B),
    bottom: BottomKind.skirt,
    bottomColor: Color(0xFF1E1B2E),
  ),
];

/// Graba un dibujo completo del avatar (sin pasarlo a píxeles).
ui.Picture recordAvatar(
  AvatarStyle style,
  AvatarLook look,
  AvatarPose pose, {
  Size size = const Size(300, 520),
  bool headOnly = false,
}) {
  final recorder = ui.PictureRecorder();
  AvatarPainter(
    style: style,
    look: look,
    pose: pose,
    headOnly: headOnly,
  ).paint(Canvas(recorder), size);
  return recorder.endRecording();
}

/// Milisegundos promedio por dibujo de [draw] tras calentar.
double _averageMs(void Function() draw, {int rounds = 3}) {
  for (var i = 0; i < 2; i++) {
    draw();
  }
  final watch = Stopwatch()..start();
  for (var i = 0; i < rounds; i++) {
    draw();
  }
  return watch.elapsedMicroseconds / 1000 / rounds;
}

/// Píxeles de un dibujo del avatar (a mitad de tamaño, para ir rápido).
Future<List<int>> _pixels(AvatarStyle style, AvatarLook look) async {
  final picture = recordAvatar(
    style,
    look,
    AvatarPose.waving,
    size: const Size(150, 260),
  );
  final image = await picture.toImage(150, 260);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Cada apariencia de [base] cambiando un solo rasgo a la vez.
List<AvatarStyle> _oneChangeAtATime(AvatarStyle base) => [
  for (final v in AvatarGender.values) base.copyWith(gender: v),
  for (final v in BodyBuild.values) base.copyWith(build: v),
  for (final v in BodyHeight.values) base.copyWith(height: v),
  for (final slider in BodySlider.values)
    for (final v in const [-1.0, 1.0])
      base.copyWith(proportions: base.proportions.withValue(slider, v)),
  for (final v in SkinTone.values) base.copyWith(skin: v),
  for (final v in FaceShape.values) base.copyWith(faceShape: v),
  for (final v in HairStyle.values) base.copyWith(hairStyle: v),
  for (final v in const [HairColor.blonde, HairColor.darkBrown])
    base.copyWith(hairColor: v),
  for (final v in FacialHair.values) base.copyWith(facialHair: v),
];

void main() {
  // Presupuesto en modo debug (las pruebas corren sin optimizar; en el
  // teléfono, en modo release, es varias veces más rápido). Es holgado a
  // propósito para no fallar en un equipo lento, pero ajustado para
  // detectar que un cambio vuelva el avatar mucho más pesado. Medido el
  // 2026-12-07: ~14 ms antes de guardar las formas; ~4 ms después (y ~7 ms
  // con los cambios seguidos, que incluyen mover un deslizador).
  const budgetMs = 10.0;

  test(
    'el avatar con formas guardadas es idéntico a dibujarlo desde cero',
    () async {
      // Si una forma guardada no tuviera en su clave algo de lo que depende,
      // al cambiar ese rasgo se vería la forma vieja. Se compara cada cambio
      // dibujado justo después del anterior contra el mismo dibujo con el
      // caché vacío.
      const look = AvatarLook(
        top: TopKind.shirt,
        topColor: Color(0xFF8FB3D9),
        bottom: BottomKind.jeans,
        bottomColor: Color(0xFF34507A),
        outer: OuterKind.coat,
        outerColor: Color(0xFFB89A74),
        scarfColor: Color(0xFFE6DAB8),
        bagColor: Color(0xFF9A5B33),
      );
      final styles = [
        for (final base in const [
          AvatarStyle(gender: AvatarGender.male),
          AvatarStyle(gender: AvatarGender.female),
        ])
          ..._oneChangeAtATime(base),
      ];
      final stale = <String>[];
      for (final (i, style) in styles.indexed) {
        final warm = await _pixels(style, look);
        clearAvatarShapeCache();
        final cold = await _pixels(style, look);
        var same = warm.length == cold.length;
        for (var k = 0; same && k < warm.length; k++) {
          same = warm[k] == cold[k];
        }
        if (!same) stale.add('#$i ${style.toJson()}');
      }
      expect(stale, isEmpty, reason: 'Se dibujaron formas viejas');
    },
  );

  test('dibujar el avatar completo cabe en el presupuesto', () {
    var total = 0.0;
    var count = 0;
    var worst = 0.0;
    for (final style in avatarTestStyles) {
      for (final look in avatarTestLooks) {
        for (final pose in AvatarPose.values) {
          final ms = _averageMs(
            () => recordAvatar(style, look, pose).dispose(),
          );
          total += ms;
          worst = ms > worst ? ms : worst;
          count++;
        }
      }
    }
    final average = total / count;
    // ignore: avoid_print
    print(
      'Avatar: ${average.toStringAsFixed(2)} ms promedio, '
      '${worst.toStringAsFixed(2)} ms el peor ($count combinaciones)',
    );
    expect(average, lessThan(budgetMs));
  });

  test('cambiar de ropa o arrastrar un deslizador cabe en el presupuesto', () {
    // Lo que pasa en el armario y el editor: la misma persona, cambiando
    // una cosa a la vez.
    var style = avatarTestStyles[1];
    final watch = Stopwatch()..start();
    var frames = 0;
    for (var i = 0; i < 3; i++) {
      for (final look in avatarTestLooks) {
        recordAvatar(style, look, AvatarPose.standing).dispose();
        frames++;
      }
    }
    for (var v = -1.0; v <= 1.0; v += 0.1) {
      style = style.copyWith(
        proportions: style.proportions.withValue(BodySlider.waist, v),
      );
      recordAvatar(style, avatarTestLooks[1], AvatarPose.standing).dispose();
      frames++;
    }
    final average = watch.elapsedMicroseconds / 1000 / frames;
    // ignore: avoid_print
    print('Cambios seguidos: ${average.toStringAsFixed(2)} ms por dibujo');
    expect(average, lessThan(budgetMs));
  });
}
