import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_service.dart';
import '../../core/data/annie_providers.dart';
import '../../core/network/annie_api.dart';
import '../onboarding/onboarding_providers.dart';
import '../profile/domain/annie_profile.dart';
import 'data/profile_sync.dart';

final profileSyncProvider = Provider<ProfileSync>(
  (ref) => ProfileSync(
    ref.watch(annieApiProvider),
    ref.watch(annieRepositoryProvider),
  ),
);

/// Resultado de iniciar sesión o registrarse, para mostrarlo en pantalla.
class AccountResult {
  const AccountResult({this.confirmEmail = false, this.syncWarning});

  /// La cuenta se creó, pero hay que confirmar el correo antes de entrar.
  final bool confirmEmail;

  /// La sesión se inició, pero el perfil no se pudo sincronizar.
  final String? syncWarning;
}

final accountActionsProvider = Provider<AccountActions>(AccountActions.new);

class AccountActions {
  AccountActions(this._ref);

  final Ref _ref;

  AuthService get _auth {
    final auth = _ref.read(authServiceProvider);
    if (auth == null) {
      throw const AuthFailure('Las cuentas no están configuradas.');
    }
    return auth;
  }

  /// Lanza [AuthFailure].
  Future<AccountResult> signIn(String email, String password) async {
    final user = await _auth.signIn(email, password);
    return AccountResult(syncWarning: await _afterSignIn(user));
  }

  /// Lanza [AuthFailure].
  Future<AccountResult> signUp(String email, String password) async {
    final outcome = await _auth.signUp(email, password);
    if (outcome == SignUpOutcome.confirmEmail) {
      return const AccountResult(confirmEmail: true);
    }
    final user = _auth.currentUser;
    if (user == null) return const AccountResult();
    return AccountResult(syncWarning: await _afterSignIn(user));
  }

  /// Cierra la sesión. Los datos del dispositivo se quedan donde están.
  Future<void> signOut() => _auth.signOut();

  /// Sube el perfil si hay sesión. No falla: un error solo se registra y el
  /// perfil se vuelve a subir en el próximo cambio o inicio de sesión.
  void pushProfileInBackground(AnnieProfile profile) {
    final auth = _ref.read(authServiceProvider);
    if (auth?.currentUser == null) return;
    unawaited(
      _ref.read(profileSyncProvider).push(profile).catchError((Object error) {
        debugPrint('No se pudo subir el perfil: $error');
      }),
    );
  }

  /// Devuelve un aviso si la sincronización falló (la sesión sigue iniciada).
  Future<String?> _afterSignIn(AccountUser user) async {
    // Primero los datos locales de esta cuenta: nunca los de la anterior.
    await _ref.read(localSpaceSwitcherProvider)(user.id);
    try {
      final remote = await _ref.read(profileSyncProvider).syncAfterSignIn(user);
      _ref.invalidate(profileProvider);
      // La bienvenida es por cuenta: si la cuenta ya tenía perfil (la hizo
      // en otro dispositivo), no se repite aquí.
      if (remote != null && !_ref.read(onboardedProvider)) {
        await _ref.read(onboardedProvider.notifier).complete();
      }
      return null;
    } on ProfileSyncException catch (error) {
      return error.message;
    }
  }
}
