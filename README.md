# ANNIE — Asistente Inteligente de Vestuario

Armario digital inteligente: aplicación Flutter para Android y backend FastAPI.

La fase 1 (fundación) incluye la app con identidad ANNIE, tema y navegación
inicial, y la API con configuración por entorno y `GET /health`. Todavía no
integra autenticación, base de datos, Supabase, IA ni funciones del armario.
Las decisiones de arquitectura están en [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Requisitos previos

- Windows, Android SDK y Flutter/Dart recientes (el proyecto exige Dart
  `^3.13.7`, Android Gradle Plugin 9.1 y Gradle 9.3).
- Python 3.12 o posterior.

## Preparar el backend (Windows CMD)

Desde la raíz del repositorio:

```bat
python -m venv .venv
call .venv\Scripts\activate.bat
python -m pip install -r backend\requirements-dev.txt
copy backend\.env.example backend\.env
cd backend
python -m uvicorn app.main:app --reload
```

La API queda disponible en `http://127.0.0.1:8000`; la comprobación es
`http://127.0.0.1:8000/health` y la documentación interactiva está en
`http://127.0.0.1:8000/docs`. El endpoint de salud confirma que la API responde,
no comprueba servicios externos ni una base de datos. Las rutas de negocio
usarán el prefijo `/api/v1`.

Para ejecutar las pruebas desde la raíz, en otra ventana CMD:

```bat
call .venv\Scripts\activate.bat
python -m pytest
```

Las pruebas usan `fastapi.testclient`, que desde Starlette 1.6 funciona con
`httpx2`; por eso `requirements-dev.txt` instala `httpx2` y exige
`starlette>=1.6`.

## Ejecutar y validar Flutter

Desde la raíz:

```bat
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

Conecta un dispositivo Android o inicia un emulador. La app usa por defecto
`http://10.0.2.2:8000/api/v1` (el equipo anfitrión visto desde el emulador). Para
otro backend:

```bat
flutter run --dart-define=API_BASE_URL=https://mi-api.example.com/api/v1
```

HTTP sin TLS solo está permitido en compilaciones de depuración.

### Compilación release

El release no se firma con claves de depuración. Crea un keystore y el archivo
`mobile\android\key.properties` (excluido de Git) siguiendo
https://flutter.dev/to/reference-keystore:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:\\ruta\\fuera\\del\\repo\\upload-keystore.jks
```

Sin ese archivo, el release queda sin firmar y no se puede instalar ni publicar.

## Configuración y seguridad

`backend\.env.example` contiene valores de ejemplo. El archivo local
`backend\.env` se excluye de Git; no agregues credenciales ni claves reales al
repositorio o a la aplicación móvil. En Flutter solo se configuran valores
públicos con `--dart-define`. `DATABASE_URL` queda vacío hasta que se
implemente la conexión a una base de datos.

## Documentación

- [Arquitectura](docs/ARCHITECTURE.md): decisiones, autenticación, fotografías e IA
- [Requisitos](docs/REQUIREMENTS.md)
- [Diseño de datos](docs/DATABASE.md)
- [Hoja de ruta](docs/ROADMAP.md)
