import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/annie_providers.dart';
import '../account/account_providers.dart';

const onboardingDoneSettingKey = 'onboarding_done';

/// Si la bienvenida ya se completó, leído antes de arrancar la app.
/// `main.dart` lo configura; por defecto (pruebas) se da por completada.
final initialOnboardedProvider = Provider<bool>((ref) => true);

/// `false` mientras el usuario nuevo no termine la bienvenida.
final onboardedProvider = NotifierProvider<OnboardedController, bool>(
  OnboardedController.new,
);

class OnboardedController extends Notifier<bool> {
  @override
  // `watch`: al cambiar de cuenta se vuelve a leer de sus datos locales.
  bool build() => ref.watch(initialOnboardedProvider);

  /// Guarda que la bienvenida terminó y muestra la app.
  Future<void> complete() async {
    final repository = ref.read(annieRepositoryProvider);
    await repository.setSetting(
      onboardingDoneSettingKey,
      DateTime.now().toIso8601String(),
    );
    state = true;
    // Con sesión, la cuenta recuerda que la bienvenida ya se hizo.
    ref
        .read(accountActionsProvider)
        .pushProfileInBackground(await repository.getProfile());
  }
}
