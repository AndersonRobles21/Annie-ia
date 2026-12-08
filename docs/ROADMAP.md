# ANNIE — Hoja de ruta

## Fase 1 — Fundación (implementada; pendiente validar Flutter y Android)

**Alcance:** estructura Flutter Android y FastAPI, configuración por entorno,
base declarativa SQLAlchemy sin conexión y endpoint de salud.

**Aceptación:** `flutter analyze` y `flutter test` pasan; FastAPI inicia;
`GET /health` responde `200` con `{"status":"ok"}`; Pytest pasa; no se
versionan entornos virtuales ni secretos.

## Fase 2 — Persistencia local (implementada; pendiente validar en Android)

**Alcance:** SQLite con Drift como fuente de verdad local, fotos comprimidas
en la carpeta privada de la app, edición y eliminación de prendas y outfits,
estado de prenda (disponible, lavandería, prestada), "me lo puse hoy",
"planear mañana" y tema guardado. Detalle en
[ARCHITECTURE](ARCHITECTURE.md#persistencia-local-fase-2).

**Aceptación:** los datos y fotos sobreviven a cerrar la app; pruebas del
repositorio (incluida reapertura de la base) pasan; la cámara y la galería
generan fotos comprimidas y bien orientadas en un dispositivo Android.

## Fase 3 — Cuentas y sincronización (código listo; falta conectar Supabase real)

**Alcance:** Supabase Auth en Flutter, cliente Dio con interceptor de sesión,
verificación de JWT en FastAPI, conexión a PostgreSQL, modelos SQLAlchemy,
migraciones Alembic y autorización por usuario antes de habilitar CRUD del
armario.

**Aceptación:** migraciones reproducibles; peticiones sin identidad válida se
rechazan; un usuario no puede leer ni modificar los datos de otro; secretos solo
en configuración del servidor.

## Fase 4 — Armario en la nube e imágenes

**Alcance:** alta, listado paginado y detalle de prendas; compresión en el
dispositivo, subida directa a Storage privado con RLS, miniaturas y caché de
imágenes.

**Aceptación:** la lista no descarga originales en bloque; errores de carga son
recuperables; las imágenes privadas no pueden leerse sin autorización.

## Fase 5 — Análisis asistido

**Alcance:** capa de proveedor de IA con un adaptador gratuito (Gemini nivel
gratuito u Ollama local; DeepSeek es de pago y se sustituye),
análisis de imágenes asíncrono, avisos de calidad de foto, validación de
resultados y edición de atributos sugeridos.

**Aceptación:** abrir el armario no dispara análisis; fallos no pierden la
prenda; resultados se validan y pueden corregirse manualmente.

## Fase 6 — Recomendaciones (implementada en local; pendiente validar en Android)

**Alcance:** candidatos de atuendos con reglas y ranking inicial, valoración y
ajuste gradual por preferencias.

**Aceptación:** combinaciones respetan reglas configuradas; feedback se guarda y
afecta al orden de manera verificable.

## Fase 7 — Avatar y beta

**Alcance:** visualización inicial 2D y endurecimiento de seguridad,
observabilidad y rendimiento.

**Aceptación:** prendas sin representación gráfica tienen una alternativa
clara; pruebas Android y aislamiento de usuarios pasan; el armario se mantiene
utilizable con cientos de elementos y carga progresiva.

Las fechas, límites de carga, objetivos de latencia, política de imágenes y
alcance final del avatar se acordarán antes de las fases correspondientes.
