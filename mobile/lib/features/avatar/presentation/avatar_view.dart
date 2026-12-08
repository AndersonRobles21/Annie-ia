import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../wardrobe/domain/garment.dart';
import '../avatar_providers.dart';
import '../domain/avatar_look.dart';
import '../domain/avatar_style.dart';
import 'avatar_painter.dart';

export 'avatar_painter.dart' show avatarAspectRatio;

/// Avatar del usuario (con su apariencia guardada) vistiendo [garments].
class AvatarView extends ConsumerWidget {
  const AvatarView({
    super.key,
    required this.garments,
    this.style,
    this.pose = AvatarPose.standing,
  });

  final List<Garment> garments;

  /// Apariencia a mostrar; por defecto, la guardada por el usuario.
  final AvatarStyle? style;

  final AvatarPose pose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance =
        style ?? ref.watch(avatarStyleProvider).value ?? const AvatarStyle();
    final names = [for (final g in garments) g.name].join(', ');
    return Semantics(
      image: true,
      label: garments.isEmpty ? 'Avatar sin prendas' : 'Avatar con $names',
      excludeSemantics: true,
      child: AvatarFigure(
        look: AvatarLook.fromGarments(garments),
        style: appearance,
        pose: pose,
        alive: true,
      ),
    );
  }
}

/// Solo la figura, para vistas previas.
///
/// Con [alive] respira y parpadea. Es barato: la respiración solo escala la
/// capa ya dibujada (el avatar no se vuelve a dibujar) y el parpadeo
/// repinta una capa aparte con los párpados, unas décimas de segundo cada
/// pocos segundos. Se detiene si otra pantalla lo tapa o si el sistema pide
/// reducir animaciones.
class AvatarFigure extends StatefulWidget {
  const AvatarFigure({
    super.key,
    required this.look,
    required this.style,
    this.pose = AvatarPose.standing,
    this.alive = false,
  });

  final AvatarLook look;
  final AvatarStyle style;
  final AvatarPose pose;
  final bool alive;

  /// Apaga la respiración y el parpadeo en toda la app (las pruebas lo
  /// desactivan: una animación sin fin no deja terminar `pumpAndSettle`).
  static bool idleAnimations = true;

  @override
  State<AvatarFigure> createState() => _AvatarFigureState();
}

class _AvatarFigureState extends State<AvatarFigure>
    with TickerProviderStateMixin {
  AnimationController? _breath;
  AnimationController? _blink;
  Timer? _nextBlink;
  final _random = math.Random();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AvatarFigure old) {
    super.didUpdateWidget(old);
    _sync();
  }

  /// Arranca o detiene las animaciones según [AvatarFigure.alive].
  void _sync() {
    final on =
        widget.alive &&
        AvatarFigure.idleAnimations &&
        !MediaQuery.disableAnimationsOf(context);
    if (on && _breath == null) {
      _breath = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1900),
      )..repeat(reverse: true);
      _blink = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 90),
      );
      _scheduleBlink();
    } else if (!on && _breath != null) {
      _stop();
    }
  }

  void _scheduleBlink() {
    _nextBlink = Timer(
      Duration(milliseconds: 2500 + _random.nextInt(3500)),
      () async {
        final blink = _blink;
        if (blink == null) return;
        await blink.forward();
        await blink.reverse();
        if (mounted && _blink != null) _scheduleBlink();
      },
    );
  }

  void _stop() {
    _nextBlink?.cancel();
    _nextBlink = null;
    _breath?.dispose();
    _blink?.dispose();
    _breath = null;
    _blink = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // El avatar es un dibujo costoso: aislarlo evita repintarlo cuando se
    // desplaza o anima lo que lo rodea.
    Widget figure = RepaintBoundary(
      child: CustomPaint(
        painter: AvatarPainter(
          style: widget.style,
          look: widget.look,
          pose: widget.pose,
        ),
      ),
    );
    final breath = _breath;
    final blink = _blink;
    if (breath != null && blink != null) {
      figure = AnimatedBuilder(
        animation: breath,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(breath.value);
          // Desde los pies: el pecho sube un poco al inspirar.
          return Transform(
            alignment: const Alignment(0, 0.97),
            transform: Matrix4.diagonal3Values(1 + t * 0.004, 1 + t * 0.009, 1),
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.topLeft,
          fit: StackFit.expand,
          children: [
            figure,
            RepaintBoundary(
              child: CustomPaint(
                painter: AvatarBlinkPainter(
                  style: widget.style,
                  pose: widget.pose,
                  closed: blink,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return AspectRatio(aspectRatio: avatarAspectRatio, child: figure);
  }
}

/// Cabeza y hombros del avatar (vistas previas de pelo y rasgos).
class AvatarBust extends StatelessWidget {
  const AvatarBust({super.key, required this.style, this.look});

  final AvatarStyle style;
  final AvatarLook? look;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: AvatarPainter(
          style: style,
          look: look ?? AvatarLook.empty,
          pose: AvatarPose.standing,
          headOnly: true,
        ),
      ),
    ),
  );
}
