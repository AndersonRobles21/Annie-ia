# ANNIE — Asistente Inteligente de Vestuario

Armario digital inteligente: aplicación Flutter (Android) y backend FastAPI.
La app guarda tus prendas con foto, arma outfits, te sugiere qué ponerte según
el clima y muestra un avatar 2D vestido con tu ropa.

> **Estado (2026-12-07):** Fases 1 y 2 implementadas. **Fase 3 (cuentas)
> conectada al Supabase real:** en Chrome la cuenta se crea, inicia sesión y
> guarda el perfil; falta probarla en otro navegador y en Android, y cada
> cuenta ya tiene su propio armario local. Partes de las Fases 5
> (análisis con IA) y 7 (avatar) están adelantadas. Nada se ha probado aún en
> un dispositivo Android: solo en Chrome y con pruebas automáticas.

---

## 0. Cómo retomar

Los pasos para volver al proyecto (comprobar, arrancar, qué hacer y en qué
orden) están en **[RETOMAR.md](RETOMAR.md)**.

---

## 1. En qué fase vamos

| Fase | Nombre | Estado |
|------|--------|--------|
| 1 | Fundación | ✅ Hecha (falta validar en Android) |
| 2 | Persistencia local | ✅ Hecha (falta validar en Android) |
| 3 | Cuentas y sincronización | 🟡 **En curso** — conectada a Supabase real y probada en Chrome; falta otro navegador y Android. Solo se sincroniza el perfil; un armario local por cuenta |
| 4 | Armario en la nube e imágenes | ⬜ Sin empezar |
| 5 | Análisis asistido por IA | 🟡 Parcial (análisis síncrono, sin guardar) |
| 6 | Recomendaciones | ✅ En local (reglas, ranking y «me gusta / no me gusta»; falta probar en Android) |
| 7 | Avatar y beta | 🟡 Parcial (avatar 2D hecho; falta endurecer para beta) |

Detalle y criterios de aceptación de cada fase: [docs/ROADMAP.md](docs/ROADMAP.md).

---

## 2. Qué se ha hecho

### App móvil (Flutter, `mobile/`)

- **Identidad y navegación:** tema ANNIE (claro/oscuro guardado), barra de
  navegación y router propio con las pantallas Inicio, Armario, Outfits,
  Historial y Perfil.
- **Armario:** alta de prendas con foto (cámara o galería), detalle, edición y
  eliminación; estado de la prenda (disponible, lavandería, prestada).
- **Fotos:** compresión y orientación nativa en Android (`PhotoProcessor.kt`),
  fotos guardadas en la carpeta privada de la app y **recorte de fondo liso en
  el dispositivo** (sin enviar la foto a ningún servicio). El recorte conserva
  las dos piezas de un par de zapatos.
- **Guía de fotos:** mini tutorial de 4 pasos (luz y fondo, ropa, zapatos y
  revisar antes de guardar). Sale solo la primera vez que se toca *Cámara* o
  *Galería* (ajuste local `photo_guide_seen`) y después se abre desde Perfil
  («Cómo fotografiar tus prendas») o desde el enlace «¿Cómo tomar la foto?»
  del formulario.
- **Un armario por cuenta:** cada cuenta usa su propia base local
  (`annie_<id>`) y carpeta de fotos (`photos_<id>`); la base anterior pasa a
  la primera cuenta que inicia sesión.
- **Outfits:** constructor de outfits, detalle, "me lo puse hoy", "planear
  mañana" y calendario/historial de uso.
- **Persistencia local:** SQLite con Drift como fuente de verdad; repositorio
  en memoria para pruebas y modo demo con datos de ejemplo.
- **Clima:** pronóstico con Open-Meteo (gratis, sin clave) para sugerir ropa.
- **Avatar 2D:** maniquí dibujado con `CustomPainter`, editable desde el perfil
  (género, gafas, estilo) y vestido con las prendas recortadas. Desde el
  editor se abre a pantalla completa para verlo de cerca (dos dedos, rueda
  del mouse, doble toque o el botón «Ver cara» / «Ver completo»).
- **Análisis con IA:** la pantalla de agregar prenda envía la foto al backend
  y rellena categoría, color y demás atributos sugeridos.
- **Estado:** Riverpod.

### Backend (FastAPI, `backend/`)

- Configuración por entorno (`pydantic-settings`, `.env`).
- `GET /health`.
- Verificación de las sesiones de Supabase (JWKS). No rechaza tokens con
  `iat` en el futuro (el reloj del PC de desarrollo va atrasado), pero sí
  comprueba la caducidad; si rechaza un token, la consola muestra el motivo.
- `POST /api/v1/garments/analyze`: análisis de la foto de una prenda con una
  capa de proveedor de IA intercambiable y un adaptador **Gemini** (nivel
  gratuito, modelo configurable con `GEMINI_MODEL`). Sin clave responde `503`.
  Limitado a 10 análisis por IP y minuto (`429` al pasarse) para no agotar la
  cuota gratuita.
- Base declarativa SQLAlchemy (todavía sin conexión ni modelos).

### Pruebas

- Flutter (123 pruebas a 2026-12-07): widgets, repositorio Drift (incluida
  reapertura de la base), un armario por cuenta, recorte de fondo, análisis
  de prendas, guía de fotos (sale una sola vez), avatar y clima.
- Backend (56 pruebas): Pytest para salud, sesiones, análisis y límite de
  peticiones (con un modelo falso; sin llamadas reales a Gemini).

### Documentación

- [Arquitectura](docs/ARCHITECTURE.md), [Requisitos](docs/REQUIREMENTS.md),
  [Diseño de datos](docs/DATABASE.md), [Hoja de ruta](docs/ROADMAP.md) y
  [Pendientes](docs/PENDIENTES.md) (errores conocidos y trabajo sin validar).

---

## 3. Qué falta

### Urgente (antes de seguir)

1. **Probar en un Android real o emulador.** Compilar `PhotoProcessor.kt`,
   comprobar cámara/galería y que datos y fotos sobrevivan al cerrar la app.
   Ahí también: que la guía de fotos salga una sola vez y que el recorte
   funcione con zapatos reales, y el zoom del avatar con dos dedos.
2. **Probar el análisis con IA con fotos reales:** crear la clave gratuita de
   Gemini y ponerla en `backend\.env` (ver «Backend» más abajo).
3. **Terminar de validar Supabase:** ya está conectado (`backend\.env` con
   datos reales, migración `0001` aplicada); falta iniciar sesión en otro
   navegador y ver que llega el perfil y se salta la bienvenida.

4. **Comprobar el armario por cuenta** en Chrome: al cambiar de cuenta no se
   ve el armario de la otra y, al volver, siguen sus datos.

### Por fases

- **Fase 3 (lo que queda):** terminar de validar con el Supabase real (la
  cuenta ya se crea, inicia sesión y guarda el perfil; falta comprobarlo en
  otro navegador);
  recuperar contraseña, iniciar sesión con Google y eliminar la cuenta. Las
  tablas del servidor para prendas, outfits, usos, planes y valoraciones ya
  existen, pero su sincronización Drift ↔ servidor se hace con la Fase 4.
- **Fase 4:** subida de fotos a Storage privado con RLS, miniaturas, listado
  paginado y caché de imágenes.
- **Fase 5:** análisis asíncrono (cola), resultado guardado en el servidor,
  avisos de calidad de foto y validación de resultados.
- **Fase 7:** observabilidad (errores y métricas), rendimiento con cientos de
  prendas, pruebas de aislamiento entre usuarios, distribución de la beta
  (APK por GitHub Releases o Firebase App Distribution, ambos gratis).

### Otros

- Migrar `package:flutter/material.dart` a `package:material_ui/material_ui.dart`
  (avisos solo informativos de `flutter analyze`).
- CI que ejecute `flutter analyze`, `flutter test` y `pytest` en cada cambio.
- Política de privacidad (la app maneja fotos personales) y pantalla de
  eliminar cuenta/datos.
- Decidir fechas, límites de carga, objetivos de latencia y política de
  imágenes.

---

## 4. Tecnologías recomendadas (gratuitas)

**Regla del proyecto: todo debe ser gratuito.** Solo se usan librerías open
source o servicios con plan gratuito que **no piden tarjeta de crédito**. Nada
de pago por uso, pruebas que caducan ni cuotas de registro. Los límites de los
planes gratuitos cambian: revisarlos antes de adoptar cada servicio, y si un
servicio deja de ser gratis, usar la alternativa de la tabla.

| Necesidad | Recomendación (gratis) | Alternativa (gratis) | Notas |
|-----------|------------------------|----------------------|-------|
| Autenticación | **Supabase Auth** (plan Free) | — | Email y Google; JWT verificables en FastAPI. |
| Base de datos | **Supabase PostgreSQL** (plan Free) | PostgreSQL local con Docker | El plan Free pausa proyectos inactivos una semana; se reactivan desde el panel. |
| Fotos | **Supabase Storage** + RLS (plan Free) | — | Buckets privados con URLs firmadas. Comprimir en el móvil para no pasar el límite. |
| Migraciones | **Alembic** | — | Open source. |
| Hosting del backend | **Render** (plan Free) | **Hugging Face Spaces** (Docker, CPU gratis) | Render se duerme tras inactividad (la primera petición tarda). |
| IA de visión | **Gemini API** (nivel gratuito, sin tarjeta) | **Ollama** + modelo de visión abierto (p. ej. Qwen2.5-VL) en tu PC | Implementado en `backend/app/ai/gemini.py` (sustituyó a DeepSeek, de pago). Ollama quedaría como otro adaptador. En el nivel gratuito de Gemini Google puede usar los datos para mejorar sus modelos: avisarlo en la política de privacidad. |
| IA sin servidor | **Google ML Kit** (Image Labeling y Subject Segmentation) | — | Gratis y en el dispositivo (Android): etiquetas de prenda y recorte de fondos no lisos sin enviar fotos. |
| Cola de análisis | **FastAPI BackgroundTasks** | Supabase Queues (pgmq, incluido) | Sin infraestructura extra. |
| Límite de peticiones | **slowapi** | — | Open source para FastAPI. |
| Clima | **Open-Meteo** (ya en uso) | — | Gratis y sin clave. |
| Caché de imágenes | **cached_network_image** | — | Open source. |
| HTTP en la app | **Cliente propio** (`AnnieApi`, sin dependencias) | Dio | Agrega el JWT de la sesión a cada petición al backend. |
| Errores | **Sentry** (plan Developer) | Firebase Crashlytics (plan Spark) | Ambos gratis y sin tarjeta. |
| Analítica | **Firebase Analytics** (plan Spark) | PostHog (plan Free) | Opcional. |
| CI | **GitHub Actions** | — | Gratis en repos públicos; los privados tienen minutos gratis al mes. |
| Distribución de la beta | **Firebase App Distribution** (plan Spark) | **GitHub Releases** (APK) | Google Play **no** es gratis (registro de desarrollador de pago); queda fuera hasta que se decida lo contrario. |

**Descartados por no ser gratuitos:** DeepSeek y OpenAI (pago por uso),
Google Cloud Run y otros que exigen tarjeta, Google Play Console (cuota de
registro).

---

## 5. Requisitos previos

- Windows, Android SDK y Flutter/Dart recientes (el proyecto exige Dart
  `^3.13.7`, Android Gradle Plugin 9.1 y Gradle 9.3).
- Python 3.12 o posterior.

## 6. Preparar el backend (Windows CMD)

Desde la raíz del repositorio:

```bat
python -m venv .venv
call .venv\Scripts\activate.bat
python -m pip install -r backend\requirements-dev.txt
copy backend\.env.example backend\.env
cd backend
python -m uvicorn app.main:app --reload
```

El ejemplo configura `ENVIRONMENT=development` para uso local. Si se omite
`ENVIRONMENT`, el backend usa `production` y no permite peticiones sin
autenticación cuando Supabase no está configurado.

La API queda disponible en `http://127.0.0.1:8000`; la comprobación es
`http://127.0.0.1:8000/health` y la documentación interactiva está en
`http://127.0.0.1:8000/docs`. El endpoint de salud confirma que la API responde,
no comprueba servicios externos ni una base de datos. Las rutas de negocio
usan el prefijo `/api/v1`.

**Activar el análisis con IA (gratis):** crea una clave en
<https://aistudio.google.com/apikey> (cuenta de Google, sin tarjeta) y añade a
`backend\.env` la línea `GEMINI_API_KEY=tu_clave`. Reinicia uvicorn. Si
Gemini responde que el modelo no existe o no tiene cuota, cambia
`GEMINI_MODEL` por uno con nivel gratuito (lo muestra AI Studio en «Rate
limits»). Sin clave, `/api/v1/garments/analyze` responde `503`; el resto de
la app funciona igual.

**Activar las cuentas (Supabase, plan Free):**

1. En el panel de Supabase, abre el proyecto y copia en `backend\.env`:
   - `SUPABASE_URL=https://<id-del-proyecto>.supabase.co` (Project Settings >
     API; el id tiene 20 letras y números).
   - `DATABASE_URL=` la cadena del botón **Connect > Session pooler**, con tu
     contraseña de la base en lugar de `[YOUR-PASSWORD]`. **Es secreta.**
2. Crea las tablas, desde la raíz con el entorno activado:
   ```bat
   cd backend
   alembic upgrade head
   ```
   La migración activa RLS en todas las tablas (sin políticas), así la API
   pública de Supabase no puede leerlas con la clave que va en la app; solo
   el backend accede a ellas.
3. Reinicia uvicorn. Con `SUPABASE_URL` puesto, `/api/v1/garments/analyze`
   exige sesión (`401` sin ella) y `/api/v1/me` guarda el perfil de cada
   cuenta. El backend verifica los tokens con las claves públicas del
   proyecto (JWKS); `SUPABASE_JWT_SECRET` solo hace falta en proyectos
   antiguos que firman con «Legacy JWT secret».
4. Arranca la app con la URL y la clave **publicable** (`sb_publishable_...`,
   o la antigua `anon`; nunca la `sb_secret_...`/`service_role`), ver sección 7.

Para probar la IA sin la app (útil en Chrome, donde no se pueden elegir
fotos), desde la raíz con el entorno activado:

```bat
python backend\scripts\probar_ia.py ruta\a\foto.jpg
```

Sin ruta analiza una camiseta dibujada. Cada ejecución gasta un análisis de la
cuota gratuita.

Para ejecutar las pruebas desde la raíz, en otra ventana CMD:

```bat
call .venv\Scripts\activate.bat
python -m pytest
```

Las pruebas usan `fastapi.testclient`, que desde Starlette 1.6 funciona con
`httpx2`; por eso `requirements-dev.txt` instala `httpx2` y exige
`starlette>=1.6`.

## 7. Ejecutar y validar Flutter

Desde la raíz:

```bat
cd mobile
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run
```

`build_runner` regenera el código de Drift (`*.g.dart`) cuando cambia la base
de datos. Conecta un dispositivo Android o inicia un emulador (también se
puede usar `flutter run -d chrome`, sin cámara). La app usa por defecto
`http://10.0.2.2:8000/api/v1` (el equipo anfitrión visto desde el emulador).
Para otro backend:

```bat
flutter run --dart-define=API_BASE_URL=https://mi-api.example.com/api/v1
```

Para activar las cuentas, añade el proyecto de Supabase (valores públicos):

```bat
flutter run -d chrome --web-port 5000 --dart-define=API_BASE_URL=http://localhost:8000/api/v1 --dart-define=SUPABASE_URL=https://<id>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

Sin esos dos valores la app funciona igual, sin cuentas ni tarjeta «Cuenta»
en Perfil.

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

## 8. Configuración y seguridad

`backend\.env.example` contiene valores de ejemplo. El archivo local
`backend\.env` se excluye de Git; no agregues credenciales ni claves reales al
repositorio o a la aplicación móvil. En Flutter solo se configuran valores
públicos con `--dart-define`. `DATABASE_URL` (con la contraseña de la base)
y `SUPABASE_JWT_SECRET` solo van en `backend\.env`.

## 9. Estructura

```
mobile/    App Flutter (lib/app, lib/core, lib/features/*)
backend/   API FastAPI (app/api, app/ai, app/core, app/db, tests)
docs/      Arquitectura, requisitos, datos, hoja de ruta y pendientes
```
