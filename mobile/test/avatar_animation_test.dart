import 'package:annie_mobile/features/avatar/domain/avatar_look.dart';
import 'package:annie_mobile/features/avatar/domain/avatar_style.dart';
import 'package:annie_mobile/features/avatar/presentation/avatar_painter.dart';
import 'package:annie_mobile/features/avatar/presentation/avatar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _figure({bool alive = true, bool reduceMotion = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: Center(
    child: SizedBox(
      height: 300,
      child: AvatarFigure(
        look: AvatarLook.empty,
        style: const AvatarStyle(),
        alive: alive,
      ),
    ),
  ),
);

Finder get _lids => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is AvatarBlinkPainter,
);

void main() {
  setUp(() => AvatarFigure.idleAnimations = true);
  tearDown(() => AvatarFigure.idleAnimations = false);

  testWidgets('el avatar vivo respira y parpadea, y se limpia al salir', (
    tester,
  ) async {
    await tester.pumpWidget(_figure());
    expect(_lids, findsOneWidget);
    final painter =
        tester.widget<CustomPaint>(_lids).painter! as AvatarBlinkPainter;

    // En 7 s hay al menos un parpadeo.
    var closed = false;
    for (var i = 0; i < 700; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      if (painter.closed.value > 0.9) closed = true;
    }
    expect(closed, isTrue);

    // Al quitarlo no quedan temporizadores ni animaciones pendientes.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('las miniaturas y "reducir animaciones" no se animan', (
    tester,
  ) async {
    await tester.pumpWidget(_figure(alive: false));
    expect(_lids, findsNothing);
    await tester.pumpWidget(_figure(reduceMotion: true));
    expect(_lids, findsNothing);
  });
}
