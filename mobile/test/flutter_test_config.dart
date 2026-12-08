import 'dart:async';

import 'package:annie_mobile/features/avatar/presentation/avatar_view.dart';

/// Configuración común de todas las pruebas (Flutter la carga sola).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // El avatar respira y parpadea sin fin; eso no deja terminar
  // `pumpAndSettle`.
  AvatarFigure.idleAnimations = false;
  await testMain();
}
