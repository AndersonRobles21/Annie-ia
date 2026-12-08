import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/auth/auth_service.dart';
import 'core/auth/supabase_auth_service.dart';
import 'core/config/app_config.dart';
import 'core/data/annie_providers.dart';
import 'core/data/local/local_space.dart';
import 'features/onboarding/onboarding_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final auth = await _openAuth();
  // Datos de la cuenta con sesión guardada (cada cuenta tiene los suyos).
  final space = await openLocalSpace(auth?.currentUser?.id);

  final savedTheme = await space.repository.getSetting(themeModeSettingKey);
  final themeMode = ThemeMode.values.firstWhere(
    (mode) => mode.name == savedTheme,
    orElse: () => ThemeMode.system,
  );

  runApp(
    ProviderScope(
      overrides: [
        localSpaceProvider.overrideWith(
          () => LocalSpaceController(space, openLocalSpace),
        ),
        localSpaceSwitcherProvider.overrideWith(
          (ref) => ref.read(localSpaceProvider.notifier).switchTo,
        ),
        localSpaceOwnerProvider.overrideWith(
          (ref) => (userId: ref.watch(localSpaceProvider).userId),
        ),
        annieRepositoryProvider.overrideWith(
          (ref) => ref.watch(localSpaceProvider).repository,
        ),
        photoStoreProvider.overrideWith(
          (ref) => ref.watch(localSpaceProvider).photos,
        ),
        initialOnboardedProvider.overrideWith(
          (ref) => ref.watch(localSpaceProvider).onboarded,
        ),
        initialThemeModeProvider.overrideWithValue(themeMode),
        authServiceProvider.overrideWithValue(auth),
      ],
      child: const AnnieApp(),
    ),
  );
}

/// Cuentas con Supabase si la app se compiló con `SUPABASE_URL` y
/// `SUPABASE_PUBLISHABLE_KEY`. Si no, o si falla, la app funciona sin cuentas.
Future<AuthService?> _openAuth() async {
  if (!AppConfig.accountsEnabled) return null;
  try {
    final supabase = await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
    return SupabaseAuthService(supabase.client.auth);
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'annie',
        context: ErrorDescription('al iniciar Supabase'),
      ),
    );
    return null;
  }
}
