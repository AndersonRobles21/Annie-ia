import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cuenta con sesión iniciada.
class AccountUser {
  const AccountUser({required this.id, this.email});

  final String id;
  final String? email;

  @override
  bool operator ==(Object other) =>
      other is AccountUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// Fallo de cuenta con un mensaje listo para mostrar al usuario.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

enum SignUpOutcome {
  /// La cuenta quedó creada y con sesión iniciada.
  signedIn,

  /// Supabase pide confirmar el correo antes de iniciar sesión.
  confirmEmail,
}

/// Inicio de sesión. La implementación real usa Supabase Auth; las pruebas
/// usan una falsa.
abstract interface class AuthService {
  AccountUser? get currentUser;

  /// Cambios de sesión (inicio, cierre, caducidad).
  Stream<AccountUser?> get userChanges;

  /// Token para el backend, renovado si caducó. `null` sin sesión.
  Future<String?> accessToken();

  /// Lanza [AuthFailure].
  Future<AccountUser> signIn(String email, String password);

  /// Lanza [AuthFailure].
  Future<SignUpOutcome> signUp(String email, String password);

  Future<void> signOut();
}

/// `null` si la app se compiló sin Supabase (`main.dart` lo configura).
final authServiceProvider = Provider<AuthService?>((ref) => null);

/// Cuenta actual; `null` sin sesión o sin cuentas.
final accountUserProvider = StreamProvider<AccountUser?>((ref) async* {
  final auth = ref.watch(authServiceProvider);
  if (auth == null) {
    yield null;
    return;
  }
  yield auth.currentUser;
  yield* auth.userChanges;
});
