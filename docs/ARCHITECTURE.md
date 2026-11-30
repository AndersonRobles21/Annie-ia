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
| IA | DeepSeek como proveedor inicial, detrás de una capa de abstracción |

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

El MVP local usa `LocalAnnieRepository` con datos de muestra en memoria. Los
cambios de prendas, outfits y perfil se pierden al cerrar el proceso; todavía
no hay persistencia, autenticación, sincronización ni conexión con FastAPI.
La fotografía se mantiene como bytes en memoria. La compresión, miniaturas y
guardado persistente quedan pendientes de la fase de imágenes; no se ejecuta
análisis automático ni IA en el cliente.

La familia serif del prototipo se aproxima con la fuente serif del sistema para
evitar agregar recursos externos. El diseño web y Flutter pueden diferir en
elementos propios de cada plataforma (por ejemplo, selectores nativos y áreas
seguras); cualquier diferencia no reproducible se adapta al control nativo más
cercano sin cambiar la identidad visual.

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
  `APP_ENV` y, en la fase 2, URL del proyecto Supabase y su clave publicable/
  anónima). La clave publicable de Supabase es pública por diseño: la seguridad
  la aportan RLS y la verificación en el backend.
- **Nunca en Flutter ni en Git:** clave `service_role`/secreta de Supabase,
  credenciales de PostgreSQL, clave de DeepSeek, keystore de Android.

## Flujo de autenticación (fase 2)

1. Flutter inicia sesión con Supabase Auth (`supabase_flutter`). El SDK guarda
   y renueva la sesión.
2. Cada petición de Dio a la API agrega `Authorization: Bearer <access_token>`
   mediante un interceptor. Ante un `401`, el interceptor refresca la sesión una
   vez y reintenta; si falla, envía al usuario al inicio de sesión.
3. FastAPI verifica el JWT en una dependencia común: firma, expiración, emisor
   del proyecto y audiencia `authenticated`. El `sub` del token es el `user_id`.
   Se prefiere la verificación con las claves públicas (JWKS) del proyecto,
   cacheadas en memoria; el método exacto se confirmará con la documentación
   vigente de Supabase al implementar la fase 2.
4. Toda consulta del backend filtra por el `user_id` del token. RLS en las
   tablas expuestas a clientes es una segunda barrera, no la única.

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
   `display` (detalle, lado largo ≈1600 px) y `thumb` (cuadrícula, ≈400 px).
   Formato, calidad y tamaños definitivos se fijan en la fase 3. Por defecto no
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

**DeepSeek, verificado el 2026-11-26 en la documentación oficial**
(api-docs.deepseek.com: List Models, Vision guide, Pricing, Change log):

- Modelo multimodal vigente: `deepseek-flash` (DeepSeek-V4.1-Flash); acepta
  texto e imagen y responde texto. `deepseek-v4-pro` es solo texto.
- Base URL `https://api.deepseek.com`, endpoint `/chat/completions`
  (formato OpenAI). La imagen se envía como bloque
  `{"type": "image_url", "image_url": {"url": "data:image/jpeg;base64,..."}}`,
  por URL externa o mediante su Files API.
- Formatos JPEG, PNG, GIF y WebP; hasta 32 MiB por imagen en base64/URL y
  8192 px por lado.
- Cada imagen se tokeniza según sus dimensiones (se reescala a ≈1300×1300 px
  como máximo; hasta 1024 tokens por imagen). Enviar la variante `display`
  basta y evita subir originales grandes.
- Los nombres `deepseek-v4-flash` y `deepseek-v4-flash-vision-exp` están
  retirados (se redirigen temporalmente); no se usarán.
- **Pendiente de verificar en la fase 4:** compatibilidad del modo de salida
  JSON con entradas de imagen, coste real por imagen y condiciones de uso y
  retención de datos.

La clave de DeepSeek y el identificador del modelo serán variables de entorno
del backend.

## Rendimiento

- Armario paginado por cursor en el backend; la app nunca descarga originales
  en listados.
- Miniaturas con carga diferida y caché en disco; `display` solo en el detalle.
- Compresión en el dispositivo antes de subir para reducir datos y tiempo.
- Análisis de IA una sola vez por imagen, asíncrono y persistido.
