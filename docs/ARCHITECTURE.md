# ANNIE — Arquitectura

## Estado

La fase 1 (fundación) establece la app Flutter para Android, la API FastAPI,
configuración por entorno y una comprobación de salud. Autenticación,
persistencia, imágenes, IA y recomendaciones se incorporan en las fases
siguientes (ver [ROADMAP](ROADMAP.md)). Los flujos de este documento son el
diseño acordado; los nombres de endpoints que aparecen son indicativos y se
confirmarán al implementar cada fase.

## Decisiones confirmadas

| Área | Decisión |
|---|---|
| App móvil | Flutter/Dart, Android como plataforma prioritaria |
| Estado en Flutter | Riverpod (`flutter_riverpod`), `ProviderScope` en la raíz |
| HTTP en Flutter | Dio, con interceptor de autenticación (se agrega en la fase 2) |
| API | FastAPI + Pydantic, prefijo `/api/v1` para rutas de negocio |
| Base de datos | PostgreSQL (Supabase) + SQLAlchemy + Alembic |
| Autenticación | Supabase Auth en Flutter; FastAPI verifica el JWT en cada petición |
| Fotografías | Supabase Storage privado, acceso por políticas RLS por usuario |
| Subida de fotos | Directa de Flutter a Storage con la sesión del usuario |
| IA | Gemini (nivel gratuito) detrás de una capa de abstracción |

`GET /health` queda fuera del prefijo para usarse como sonda de
infraestructura; todas las rutas de negocio irán bajo `/api/v1`.

## Componentes

- **Aplicación móvil:** presentación, captura y compresión de fotos, sesión de
  Supabase y caché de imágenes. No contiene secretos.
- **API:** reglas de negocio, autorización por propietario, orquestación de
  análisis de IA y recomendaciones. Endpoints delgados; lógica en módulos
  propios.
- **Supabase:** Auth (identidad), PostgreSQL (datos) y Storage (archivos).
- **Proveedor de IA:** invocado solo desde el backend.

## Estructura

```text
mobile/lib/
  main.dart                 arranque y ProviderScope
  app/                      MaterialApp y navegación (router.dart)
  core/config/              configuración pública vía --dart-define
  core/theme/               tema Material 3 y tokens de diseño
  core/widgets/             widgets compartidos
  features/<funcionalidad>/ presentation/ (y data/, domain/ cuando hagan falta)
backend/app/
  api/routes/               routers HTTP
  core/                     configuración e infraestructura compartida
  db/                       base declarativa de SQLAlchemy
backend/tests/
docs/
```

Cada funcionalidad nueva (armario, outfits, perfil, autenticación) se crea como
carpeta en `features/`. Las capas `data/` y `domain/` se agregan solo cuando la
funcionalidad tenga datos o lógica propios. La navegación usa rutas con nombre
de `Navigator` centralizadas en `app/router.dart`; se evaluará un paquete de
enrutamiento si aparecen enlaces profundos o redirecciones por sesión complejas.

## Alcance actual de la app Flutter

La app móvil se está convirtiendo desde el prototipo aprobado de `annie-design/`
y mantiene su paleta morada, jerarquía tipográfica, componentes y navegación.
El diseño web es la referencia; las interacciones de selección de galería y
cámara usan interfaces nativas de Android enlazadas mediante un `MethodChannel`,
no ejecutan HTML dentro de Flutter.

### Persistencia local (fase 2)

Los datos viven en el dispositivo; todavía no hay autenticación, sincronización
ni conexión con FastAPI, y no se ejecuta IA en el cliente.

- **Base de datos:** SQLite con Drift (`core/data/local/annie_database.dart`),
  abierto con `drift_flutter` (archivo en Android; WASM + OPFS/IndexedDB en
  web, con `web/sqlite3.wasm` y `web/drift_worker.js`).
  `DriftAnnieRepository` implementa `AnnieRepository`;
  `InMemoryAnnieRepository` se usa en pruebas de interfaz.
- **Esquema:** `profiles`, `profile_styles`, `profile_colors`, `garments`,
  `garment_colors`, `garment_seasons`, `garment_occasions`, `garment_images`,
  `outfits`, `outfit_items`, `outfit_wears` ("me lo puse"),
  `outfit_wear_items` (copia de las prendas de cada registro, para que editar
  un outfit no cambie el historial), `outfit_plans` (uno por día),
  `outfit_feedbacks` ("me gusta / no me gusta" por combinación de prendas) y
  `app_settings`. Ids UUID generados en el cliente, enums
  guardados por nombre, fechas como texto ISO-8601, `user_id` vacío hasta
  que exista inicio de sesión, `updated_at`/`deleted_at` (borrado suave de
  prendas y outfits) para sincronizar con Supabase más adelante.
- **Migraciones:** `schemaVersion` 3 (v2 agregó `outfit_wear_items` y
  completó los registros anteriores con la composición del outfit; v3 agregó
  `outfit_feedbacks`). Todo
  cambio de esquema sube la versión y agrega un paso en `onUpgrade`, con una
  prueba que migra desde la versión anterior; nunca se recrean tablas con
  datos del usuario. `PRAGMA foreign_keys = ON` en cada apertura.
- **Datos de demostración:** se cargan una sola vez (marca
  `demo_seeded_v1` en `app_settings`) con `is_demo = true`.
- **Fotos:** `MainActivity.kt` + `PhotoProcessor.kt` corrigen la orientación
  EXIF y comprimen en Android dos imágenes (`display` ≈1280 px, calidad 80;
  `thumb` ≈400 px, calidad 75) fuera del hilo principal. Formato WebP con
  pérdida en Android 11+ y JPEG en versiones anteriores; Dart lo reconoce por
  la firma de los bytes (`PhotoFormat.of`) para elegir la extensión y el
  `mime_type` del análisis. Estimado: ≈100–200 KB por prenda (sin medir en
  un dispositivo). Las fotos JPEG guardadas antes del cambio siguen
  funcionando. `PhotoStore` los
  escribe (temporal + renombrado) en la carpeta privada de documentos de la
  app, `photos/{garment_id}/{variante}-{token}.webp` (o `.jpg`); la base guarda solo la
  ruta relativa. Las cuadrículas usan `thumb` y el detalle `display`. Al
  reemplazar una foto, la anterior se borra solo después de confirmar el
  cambio en la base; al arrancar se eliminan archivos no referenciados. En
  web no hay cámara ni sistema de archivos: las fotos solo funcionan en
  Android.
- **Datos por cuenta (`core/data/local/local_space.dart`):** cada cuenta
  tiene su propia base (`annie_<id>`) y carpeta de fotos (`photos_<id>`), así
  que en un teléfono compartido nadie ve el armario de otra cuenta. La base
  original `annie` (con `photos/`) queda para la primera cuenta que inicia
  sesión (marca `local_owner` en `app_settings`); sin sesión se usa `annie`
  si no tiene dueño, o `annie_guest`. Al iniciar sesión se abre la base de
  esa cuenta antes de sincronizar el perfil, y la app muestra la pantalla de
  carga hasta que los datos abiertos son de la cuenta con sesión.
- **Borrado de prendas:** se quita la prenda de los outfits; los outfits que
  quedan sin prendas se eliminan. El diálogo de confirmación lo indica.
- **Riesgo conocido:** desinstalar la app o borrar sus datos elimina todo
  hasta que exista sincronización con Supabase.

### Clima

El usuario elige su ciudad en el perfil (búsqueda con la API de geocodificación
de Open-Meteo) y se guarda en `app_settings` (`weather_city`). El inicio
consulta el pronóstico del día en Open-Meteo (gratuito, sin clave) y lo reduce
a calor, templado, lluvia o frío (`classifyWeather`); el usuario puede
cambiarlo a mano. Las sugerencias priorizan outfits cuyas prendas tienen
temporadas acordes al clima. Solo se envían el texto buscado y las
coordenadas de la ciudad elegida. Sin paquetes HTTP: `dart:io` en Android y
`fetch` del navegador (`dart:js_interop`) en web.

La familia serif del prototipo se aproxima con la fuente serif del sistema para
evitar agregar recursos externos. El diseño web y Flutter pueden diferir en
elementos propios de cada plataforma (por ejemplo, selectores nativos y áreas
seguras); cualquier diferencia no reproducible se adapta al control nativo más
cercano sin cambiar la identidad visual.

### Recomendaciones (fase 6, local)

Todo corre en el dispositivo, sin servidor ni IA:
`features/recommendations/domain/outfit_recommender.dart` (lógica pura, con
pruebas en `test/outfit_recommender_test.dart`).

- **Reglas fijas:** solo prendas disponibles; un vestido, o arriba + abajo
  con al menos una ocasión en común; calzado si hay; abrigo obligatorio con
  frío o lluvia y nunca con calor; bufanda solo con frío; una combinación con
  "no me gusta" no se vuelve a proponer.
- **Orden:** encaje de temporada con el clima, armonía de colores (como
  mucho un color fuerte), estado de ánimo de "Ajustar mi día", prendas
  favoritas, lo aprendido y no repetir (prendas de los últimos 2 días y
  combinaciones de la última semana). Después se diversifica para que dos
  ideas seguidas no compartan casi todas las prendas.
- **Aprendizaje (`StylePreferences`):** cada señal suma o resta a las
  prendas, a los pares de prendas y a los pares de colores que aparecen
  juntos; los pares de colores extienden el gusto a prendas nuevas. Señales:
  "me gusta" +1, "no me gusta" −1, estrellas de outfits (4–5: +0,5; 1–2:
  −0,5), outfit favorito +0,5 y cada "me lo puse" +0,2. Cada puntuación se
  divide entre (señales + 1) para que una sola no domine.
- **Valoraciones:** se guardan por combinación (`comboKey`: ids ordenados),
  no por outfit, así valen para ideas que nunca se guardaron. En la tarjeta
  "Para hoy", "me gusta" guarda la idea como outfit sugerido; las ideas sin
  guardar también se guardan al tocar "Me lo puse" o "Ver outfit".
- El botón "Generar recomendación" del creador de outfits usa el mismo
  recomendador respetando las prendas ya elegidas.

### Avatar 2D ilustrado (implementado)

El avatar usa piezas de **Humaaans** (© 2019 Pablo Stanley, **CC BY 4.0**,
copia del espejo `github.com/Calinou/humaaans`), en
`mobile/assets/avatar/humaaans/` con su `LICENSE.md` y `README.md`. El crédito
se muestra en "Acerca de ANNIE" y en la pantalla "Tu avatar". Se renderiza con
`flutter_svg`.

- **Composición** (`presentation/avatar_view.dart`): lienzo de 300×426 con
  cabeza en (82, 0), torso en (22, 82) y piernas en (0, 187), medidas en las
  figuras completas del set; orden de dibujo: cabeza, piernas, torso.
- **Outfit → piezas** (`domain/avatar_look.dart`): abrigo/blazer → gabardina o
  chaqueta, con la prenda de arriba como camisa interior; suéter → cuello
  tortuga; otras partes de arriba → manga larga; jean → skinny; falda →
  falda; otros pantalones → pantalón ancho; vestido → cuello tortuga + falda
  del mismo color. Los zapatos van dentro de la pieza de piernas. Bolso y
  bufanda no existen en el set: se muestran como etiquetas bajo el avatar.
- **Colores** (`AvatarColorMapper`): se reemplazan por el nombre de cada
  figura del SVG (Skin/Head, Hair, Coat-Front, Pant, Skirt, Shoe…) y por los
  colores originales de piel (#B28B67/#997659); las partes traseras usan el
  color de la prenda oscurecido.
- **Personalización** (`AvatarEditorScreen`, Perfil › Tu avatar): 6 tonos de
  piel, 18 peinados (incluye hiyab y turbante) y 6 colores de pelo, guardados
  en `app_settings` (`avatar_style`).
- **Límites:** son plantillas por tipo de prenda pintadas con el color
  principal (no la foto real ni estampados); no hay camiseta de manga corta
  en el set (se usa manga larga).

El recorte de fondo de fotos (`core/photos/background_mask.dart`,
`background_remover.dart`, variante `cutout` en `garment_images`) se conserva
con sus pruebas, pero ya no se usa en la interfaz.

### Avatar y probador 3D pendientes

El MVP no dibuja un avatar 2D ni simula el ajuste o la física de prendas. Antes
de implementar el módulo 3D se deben decidir y probar el motor/renderizador
Flutter, el formato y licencia de los modelos, la estructura del esqueleto y
las prendas intercambiables, el nivel de detalle, los dispositivos Android
mínimos y la estrategia de rendimiento. También debe diseñarse cómo se
obtendrán medidas del usuario y qué validación sería necesaria para cualquier
función de talla. Hasta entonces, la interfaz informa que el avatar es futuro;
no se afirma que exista un probador virtual.

## Secretos y configuración

- **Backend:** variables de entorno y `backend/.env` (excluido de Git).
  `backend/.env.example` solo contiene valores de ejemplo.
- **Flutter:** solo valores públicos vía `--dart-define` (`API_BASE_URL`,
  `APP_ENV`, `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`, la clave publicable
  o `anon`). La clave publicable de Supabase es pública por diseño: la seguridad
  la aportan RLS y la verificación en el backend.
- **Nunca en Flutter ni en Git:** clave `service_role`/secreta de Supabase,
  credenciales de PostgreSQL, clave de Gemini, keystore de Android.

## Flujo de autenticación (fase 3)

1. Flutter inicia sesión con Supabase Auth (`supabase_flutter`, correo y
   contraseña). El SDK guarda y renueva la sesión. Las cuentas son
   opcionales: sin `SUPABASE_URL`/`SUPABASE_PUBLISHABLE_KEY` la app funciona
   solo en el dispositivo (`authServiceProvider` es `null`). Código:
   `lib/core/auth/` y `lib/features/account/`.
2. `AnnieApi` (`lib/core/network/annie_api.dart`) agrega
   `Authorization: Bearer <access_token>` a cada petición, renovando el token
   si caducó. Un `401` se muestra como «inicia sesión»; no hay reintento
   automático.
3. FastAPI verifica el JWT en una dependencia común (`app/core/auth.py`):
   firma, expiración, emisor `{SUPABASE_URL}/auth/v1`, audiencia
   `authenticated` y `role = authenticated` (la clave `anon` también es un JWT
   del proyecto y se rechaza). El `sub` es el `user_id`. Las firmas ES256/RS256
   se comprueban con las claves públicas (JWKS, cacheadas 10 min); HS256 solo
   si se configura `SUPABASE_JWT_SECRET` (proyectos antiguos), y cada
   algoritmo usa su propio tipo de clave.
4. Toda consulta del backend filtra por el `user_id` del token, que forma parte
   de la clave primaria de cada tabla (`app/db/models.py`). La migración
   inicial activa RLS sin políticas en todas las tablas de `public`: la API
   REST de Supabase (accesible con la clave publicable de la app) no puede
   leerlas; el backend se conecta como dueño de las tablas. Además, borrar un
   usuario en Supabase Auth borra sus filas (`ON DELETE CASCADE` a
   `auth.users`).
5. Sincronización actual: solo el perfil (`GET/PUT /api/v1/me`). Al iniciar
   sesión, si la cuenta ya tiene perfil se usa en el dispositivo (y se salta
   la bienvenida); si no, se sube el local. Cada cambio de perfil se sube en
   segundo plano. Prendas, outfits, usos, planes y valoraciones tienen tablas
   en el servidor (columnas JSON para listas, borrado suave con `deleted_at`)
   pero se sincronizan en la Fase 4.
6. Migraciones con Alembic (`backend/migrations`, `alembic upgrade head` desde
   `backend/`). Una prueba comprueba que la migración crea exactamente lo que
   describen los modelos y que se puede deshacer.

## Flujo de fotografías (fases 3 y 4)

```text
Flutter                       API FastAPI                 Supabase Storage
  |-- crear prenda borrador -->|  (garment_id)               |
  |  comprimir: display+thumb  |                             |
  |-- subir {user_id}/{garment_id}/... con sesión ---------->|  RLS: solo su carpeta
  |-- confirmar subida ------->|-- verificar objetos ------->|
  |                            |-- crear trabajo de análisis |
  |<-- estado: pending --------|                             |
  |                            |   (worker) leer display --->|
  |                            |   analizar con IA, guardar atributos
  |-- listar (paginado) ------>|  metadatos + claves thumb   |
  |-- URL firmada de thumb (sesión, caché local) ----------->|
```

1. **Borrador:** la app pide a la API crear la prenda en estado borrador y
   recibe su `garment_id`. Así cada archivo pertenece a un registro conocido.
2. **Compresión en el dispositivo:** se generan dos variantes antes de subir:
   `display` (detalle, lado largo ≈1280 px) y `thumb` (cuadrícula, ≈400 px),
   en WebP (JPEG en Android 10 o anterior), las mismas que ya se guardan en
   local. Por defecto no
   se sube la foto original sin comprimir (pendiente de confirmar).
3. **Subida directa:** la app sube ambas variantes al bucket privado con la
   sesión del usuario, en `{user_id}/{garment_id}/{variante}`. Las políticas RLS
   de `storage.objects` solo permiten insertar, leer y borrar objetos cuya
   primera carpeta sea el `auth.uid()` del usuario.
4. **Confirmación:** la app notifica a la API. El backend comprueba que las
   claves pertenecen al usuario y a la prenda y que los objetos existen, guarda
   claves y dimensiones, y crea un trabajo de análisis.
5. **Análisis asíncrono:** un proceso del backend lee la variante `display`
   (no la original) con credenciales de servidor, la envía al proveedor de IA y
   guarda categoría, colores, atributos y avisos de calidad. El resultado se
   reutiliza siempre; abrir el armario nunca dispara análisis.
6. **Listado:** la API devuelve páginas por cursor con metadatos y la clave de
   `thumb`. La app obtiene URLs firmadas de corta duración y las cachea usando
   la clave del objeto (no la URL firmada, que cambia). El detalle usa
   `display`.
7. **Limpieza:** borradores sin confirmar y sus archivos se eliminan tras un
   plazo; borrar una prenda elimina sus metadatos y archivos de forma
   coordinada.

**Calidad de la foto:** antes de subir, la app hará comprobaciones locales
baratas (brillo, nitidez) para pedir otra foto sin coste de red ni de IA. El
análisis de IA añade avisos de encuadre o iluminación que la app muestra con
indicaciones para repetir la fotografía.

## Proveedor de IA

El backend define una interfaz propia (por ejemplo, analizar prenda y explicar
outfit) y un adaptador por proveedor. Cambiar de proveedor no debe afectar a
rutas, modelos ni a la app. Los resultados se validan con esquemas Pydantic
antes de guardarse y el usuario puede corregirlos.

**Gemini (Google AI Studio, nivel gratuito).** Sustituyó a DeepSeek
(2026-12-07) porque el proyecto solo usa tecnologías gratuitas.

- Endpoint `POST {GEMINI_BASE_URL}/models/{GEMINI_MODEL}:generateContent`,
  clave en la cabecera `x-goog-api-key` (no en la URL, para no dejarla en
  logs). La imagen va como `inline_data` en base64 y se pide
  `responseMimeType: application/json`.
- Las cuotas gratuitas cambian por modelo; el modelo es configurable
  (`GEMINI_MODEL`, por defecto `gemini-3.5-flash-lite`, probado con una
  clave real el 2026-12-07; `gemini-2.5-flash-lite` ya no se ofrece a
  cuentas nuevas y `gemini-3.1-flash-lite` daba 503 por saturación). Si
  Google responde 503 («high demand») el adaptador reintenta una vez a los
  2 s. Comprobar en AI
  Studio («Rate limits») cuál tiene cuota gratuita.
- En el nivel gratuito Google puede usar los datos para mejorar sus modelos;
  debe indicarse en la política de privacidad.
- Las instrucciones al modelo y la lectura tolerante del JSON están en
  `app/ai/prompt.py`, compartidas por cualquier adaptador futuro (p. ej.
  Ollama local).

La clave y el modelo son variables de entorno del backend (`GEMINI_API_KEY`,
`GEMINI_MODEL`).

### Implementación actual (fase local)

Mientras no existan Supabase ni el flujo asíncrono con Storage, el análisis
es síncrono y no guarda nada:

- `POST /api/v1/garments/analyze` recibe JSON
  `{"image_base64": "...", "mime_type": "image/webp"}` (la variante `display`
  ya comprimida por la app; también acepta un data URL). Se eligió base64 en
  JSON en lugar de multipart para no agregar dependencias; cuesta ≈33 % más de
  transferencia, irrelevante con fotos de ≈150 KB.
- Valida base64, tamaño (≤4 MB) y firma del formato (JPEG, PNG o WebP) antes
  de llamar al proveedor.
- Devuelve sugerencias (`name`, `category`, `type`, `colors` ≤3, `seasons`,
  `occasions`, `quality_warnings`) con los mismos valores que los enums de la
  app. La respuesta del modelo se interpreta de forma tolerante: valores
  desconocidos se descartan y la categoría se deduce del tipo.
- Errores: 401 sin sesión (cuando `SUPABASE_URL` está configurado; sin
  Supabase solo se permite en `ENVIRONMENT=development`), 422 imagen
  inválida, 429 demasiados análisis (límite por usuario —o IP sin cuentas— y
  minuto, `ANALYZE_RATE_LIMIT_PER_MINUTE`, en memoria con
  `app/core/rate_limit.py`), 503 sin clave configurada, 502 fallo del
  proveedor (incluida la cuota gratuita agotada), 504 tiempo agotado. Los mensajes no repiten la respuesta del
  proveedor.
- Código: `backend/app/ai/` (`schemas.py`, `provider.py` con la interfaz
  `GarmentAnalyzer`, `prompt.py`, `gemini.py`) y `backend/app/api/routes/garments.py`.
  Cliente HTTP `httpx2`; las pruebas usan un proveedor falso y
  `httpx2.MockTransport`, sin llamadas reales.
- Con cuentas configuradas, el endpoint exige sesión de Supabase. Cualquier
  persona puede crear una cuenta, así que el límite por usuario sigue siendo
  la protección de la cuota gratuita.

## Rendimiento

- Armario paginado por cursor en el backend; la app nunca descarga originales
  en listados.
- Miniaturas con carga diferida y caché en disco; `display` solo en el detalle.
- Compresión en el dispositivo antes de subir para reducir datos y tiempo.
- Análisis de IA una sola vez por imagen, asíncrono y persistido.
