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
}
