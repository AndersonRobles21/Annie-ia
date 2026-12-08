import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth/auth_service.dart';
import '../core/data/annie_providers.dart';
import '../core/state/navigation_provider.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/onboarding/onboarding_providers.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import 'navigation_shell.dart';

/// Primera pantalla. Con cuentas configuradas, el acceso es obligatorio:
/// sin sesión solo se ve el formulario de inicio de sesión. Después, la
/// bienvenida para usuarios nuevos y luego la app.
class AppHome extends ConsumerWidget {
  const AppHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authServiceProvider) != null) {
      // Al cerrar sesión (o si caduca) se vuelve al formulario: se cierran
      // las pantallas abiertas encima y la app queda en la primera pestaña.
      ref.listen(accountUserProvider, (previous, next) {
        if (previous?.value != null && next.hasValue && next.value == null) {
          Navigator.of(context).popUntil((route) => route.isFirst);
          ref.read(selectedTabProvider.notifier).select(0);
        }
      });
      final account = ref.watch(accountUserProvider);
      if (!account.hasValue) return const AuthLoadingScreen();
      final user = account.value;
      if (user == null) return const AccountScreen();
      // Nunca mostrar datos locales de otra cuenta: hasta que estén abiertos
      // los de esta, se espera (el cambio es seguro de pedir varias veces).
      final owner = ref.watch(localSpaceOwnerProvider);
      if (owner != null && owner.userId != user.id) {
        Future.microtask(() => ref.read(localSpaceSwitcherProvider)(user.id));
        return const AuthLoadingScreen();
      }
    }
    return ref.watch(onboardedProvider)
        ? const NavigationShell()
        : const OnboardingScreen();
  }
}
