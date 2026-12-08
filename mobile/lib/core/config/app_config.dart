/// Configuración de la app proporcionada en compilación con `--dart-define`.
///
/// Solo admite valores públicos (URL del backend, entorno). Nunca agregues
/// claves privadas: cualquier valor compilado en la app puede extraerse.
abstract final class AppConfig {
  static const appName = 'ANNIE';

  /// URL base de la API, incluido el prefijo de versión.
  /// `10.0.2.2` es el equipo anfitrión visto desde el emulador de Android.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static bool get isProduction => environment == 'production';

  /// Proyecto de Supabase para las cuentas. La URL y la clave pública
  /// (`sb_publishable_...` o la antigua `anon`) están pensadas para ir dentro
  /// de la app: la seguridad la dan las sesiones y el RLS. Nunca pongas aquí
  /// la clave secreta (`sb_secret_...` / `service_role`) ni la contraseña de
  /// la base.
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Sin Supabase configurado la app funciona igual, solo en el dispositivo.
  static bool get accountsEnabled =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
