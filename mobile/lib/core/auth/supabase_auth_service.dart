import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'auth_service.dart';

/// [AuthService] con Supabase Auth (correo y contraseña).
class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._auth);

  final sb.GoTrueClient _auth;

  static AccountUser? _toUser(sb.User? user) =>
      user == null ? null : AccountUser(id: user.id, email: user.email);

  @override
  AccountUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Stream<AccountUser?> get userChanges =>
      _auth.onAuthStateChange.map((state) => _toUser(state.session?.user));

  @override
  Future<String?> accessToken() async {
    final session = _auth.currentSession;
    if (session == null) return null;
    if (!session.isExpired) return session.accessToken;
    try {
      final refreshed = await _auth.refreshSession();
      return refreshed.session?.accessToken;
    } on sb.AuthException {
      return null;
    }
  }

  @override
  Future<AccountUser> signIn(String email, String password) async {
    final response = await _guard(
      () => _auth.signInWithPassword(email: email.trim(), password: password),
    );
    final user = _toUser(response.user);
    if (user == null) throw const AuthFailure(_genericError);
    return user;
  }

  @override
  Future<SignUpOutcome> signUp(String email, String password) async {
    final response = await _guard(
      () => _auth.signUp(email: email.trim(), password: password),
    );
    // Con «Confirm email» activo, Supabase crea la cuenta sin sesión.
    return response.session == null
        ? SignUpOutcome.confirmEmail
        : SignUpOutcome.signedIn;
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on sb.AuthException catch (error) {
      throw AuthFailure(authErrorMessage(error.code, error.statusCode));
    } catch (_) {
      throw const AuthFailure('No hay conexión. Revisa internet.');
    }
  }
}

const _genericError = 'No se pudo completar. Inténtalo de nuevo.';

/// Mensaje en español para los códigos de error de Supabase Auth.
String authErrorMessage(String? code, String? statusCode) {
  switch (code) {
    case 'invalid_credentials':
      return 'Correo o contraseña incorrectos.';
    case 'email_not_confirmed':
      return 'Confirma tu correo con el enlace que te enviamos.';
    case 'user_already_exists' || 'email_exists':
      return 'Ya existe una cuenta con ese correo. Inicia sesión.';
    case 'weak_password':
      return 'La contraseña es muy débil: usa al menos 8 caracteres.';
    case 'email_address_invalid' || 'validation_failed':
      return 'Revisa el correo: no parece válido.';
    case 'over_request_rate_limit' || 'over_email_send_rate_limit':
      return 'Demasiados intentos. Espera unos minutos.';
    case 'signup_disabled':
      return 'El registro de cuentas está desactivado.';
  }
  if (statusCode == '429') return 'Demasiados intentos. Espera unos minutos.';
  return _genericError;
}
