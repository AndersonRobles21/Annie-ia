# ANNIE — Pendientes

Errores sin corregir, cosas sin validar y trabajo que falta. Se actualiza en
cada cambio: al resolver algo, se quita de aquí. La planificación por fases
está en [ROADMAP](ROADMAP.md).

Última actualización: 2026-12-07.

## Errores conocidos

Ninguno: las 123 pruebas de Flutter y las 56 del backend pasan (2026-12-07).

Resuelto el 2026-12-07: el backend rechazaba las sesiones reales («The token
is not yet valid (iat)») porque el reloj del PC de desarrollo va ~56 s
atrasado (lo sincroniza el servidor de la red local). Ya no se exige que
`iat` no esté en el futuro; la caducidad sí se verifica. Si un token sale
rechazado, la consola del backend muestra el motivo (`Token rechazado: …`).

## Sin validar

- [ ] **Fase 3 contra el Supabase real (2026-12-07).** Comprobado en Chrome:
  la cuenta se crea e inicia sesión, el backend acepta los tokens reales
  (JWKS, ES256), `GET /me` da 404 la primera vez y `PUT /me` guarda el
  perfil (nombre, estilos, colores y bienvenida) en `profiles`. Falta:
  - iniciar sesión en otro navegador y ver que llegan nombre, estilo y
    colores y que se salta la bienvenida;
  - probar `supabase_flutter` en Android (guardado de sesión).
- [ ] **Chrome en modo debug puede no cargar la app.** Con más de 2.000
  módulos, Chrome a veces falla con `net::ERR_INSUFFICIENT_RESOURCES`. Usar
  `flutter run -d chrome --release --web-port 5000
  --dart-define-from-file=dart_defines.json` para probar flujos completos.
- [ ] **Con `SUPABASE_URL` puesto, el análisis con IA exige sesión.** Si se
  arranca la app sin `SUPABASE_URL`/`SUPABASE_PUBLISHABLE_KEY` contra ese
  backend, el análisis responde «Inicia sesión» y no hay dónde hacerlo.
  Arrancar siempre la app con ambos valores cuando el backend los tenga.

- [ ] **Nada se ha probado en Android.** No hay Android SDK en el equipo de
  desarrollo; solo se prueba en Chrome. Falta comprobar:
  - que compile `PhotoProcessor.kt` (escrito sin compilar);
  - cámara y galería: orientación y compresión de las fotos (desde
    2026-12-07 en WebP ≈1280 px en Android 11+, JPEG en anteriores; medir
    cuánto pesa cada prenda y que la nitidez del detalle sea suficiente);
  - que datos y fotos sobrevivan a cerrar la app (Fase 2).
- [ ] **Análisis IA con fotos reales de prendas.** Gemini ya responde con la
  clave real (2026-12-07, `gemini-3.5-flash-lite`), pero solo se ha probado
  con una camiseta dibujada. Probar con fotos reales:
  `python backend\scripts\probar_ia.py ruta\foto.jpg`. Vigilar la cuota
  diaria en AI Studio.
- [ ] **Cambio automático de modelo si Gemini se satura.** Hoy, si
  `gemini-3.5-flash-lite` responde 503 (saturado) o 429 (sin cuota), el
  análisis falla y hay que cambiar `GEMINI_MODEL` a mano. Hacer que
  `backend/app/ai/gemini.py` pruebe un modelo de respaldo
  (`GEMINI_FALLBACK_MODEL`, p. ej. `gemini-3.1-flash-lite`). Motivo: el
  2026-12-07, 3 de 8 solicitudes fueron 503; cada modelo tiene su propia
  cuota gratuita (15/min y 500/día, compartida por todos los usuarios con
  la misma clave). Con pruebas `MockTransport` en
  `backend/tests/test_garment_analysis.py`. Ver Paso 4 de `RETOMAR.md`.
- [ ] **Flujo completo de análisis en la app.** En Chrome no se puede elegir
  foto (el canal de cámara es solo Android), así que el análisis desde la
  pantalla de agregar prenda solo está probado con pruebas de widget.

- [ ] **Nuevo sombreado del avatar (2026-12-07).** Contorno, volumen, sombras
  y brillos solo se revisaron en imágenes generadas desde pruebas, no en la
  app abierta en Chrome. Comprobar que se vea igual y que el editor no se
  trabe al mover los deslizadores. Lo mismo para la respiración y el
  parpadeo: ver que se vean naturales y que no consuman de más en un
  teléfono real.
- [ ] **Caché de formas del avatar (2026-12-07).** El avatar guarda las
  formas ya calculadas (uniones de piezas, pelo, brazos...): dibujarlo bajó
  de ~14 ms a ~4 ms en modo debug, con píxeles idénticos (comprobado en 192
  imágenes). `test/avatar_performance_test.dart` vigila el tiempo y que
  nunca se vea una forma vieja. Falta medirlo en un teléfono real (modo
  release) y vigilar la memoria: guarda hasta 2000 formas (~4 personas con
  todos sus outfits y poses). Si un peinado nuevo usa un dato que no está en
  `_hairKey`, la prueba falla: hay que añadirlo a esa clave.
- [ ] **Bienvenida de usuario nuevo (2026-12-07).** Asistente de 5 pasos
  (nombre, avatar, estilo y colores, ciudad, primera prenda) que aparece en
  la primera apertura; el armario empieza vacío y los ejemplos son
  opcionales. Probado solo con pruebas de widget: revisarlo en Chrome
  (`flutter run -d chrome` abre un perfil de Chrome nuevo en cada ejecución,
  así que la bienvenida sale siempre) y en Android. Las instalaciones que ya
  tenían los datos de ejemplo no la ven.

- [ ] **Guía de fotos (2026-12-07).** Tutorial de 4 pasos (luz y fondo,
  ropa, zapatos, revisar) que sale la primera vez que se toca Cámara o
  Galería; luego desde Perfil o «¿Cómo tomar la foto?». Probado con pruebas
  de widget. Falta: verlo en Chrome (Perfil) y en Android, y fotografiar
  zapatos reales siguiendo la guía para confirmar que el recorte deja el par
  completo (con fondo poco contrastado puede fallar y usar la ilustración).
- [ ] **Avatar a pantalla completa (2026-12-07).** Zoom con dos dedos, rueda,
  doble toque y «Ver cara», abierto desde el editor del avatar. Revisar en
  Chrome y en un teléfono que el zoom sea fluido y la cara se vea nítida.

- [ ] **Recomendaciones con «me gusta / no me gusta» (2026-12-07).**
  Probadas solo con pruebas (reglas, orden según valoraciones, migración a
  la versión 3 de la base). Revisar en el teléfono que las ideas sean
  sensatas con un armario real y ajustar los pesos de
  `outfit_recommender.dart` si hace falta. Las valoraciones son locales:
  la tabla `outfit_feedbacks` ya existe en el servidor; sincronizarlas en la
  Fase 4.

## Falta hacer

- [ ] **Cuentas: lo que falta de la Fase 3.** Recuperar contraseña
  (Supabase la envía por correo; falta la pantalla y el enlace de vuelta a la
  app), iniciar sesión con Google y eliminar la cuenta con sus datos (requiere
  una función del servidor con la clave secreta; los datos ya se borran en
  cascada al borrar el usuario). Política de privacidad.
- [ ] **Sincronizar prendas, outfits, usos, planes y valoraciones (Fase 4).**
  Las tablas ya existen en el servidor (migración `0001`), pero solo el
  perfil se sincroniza. Hace falta marcar cambios pendientes en Drift
  (nueva versión del esquema), endpoints por usuario y resolver conflictos
  por `updated_at`.
- [ ] **Un armario por cuenta en el dispositivo (2026-12-07).** Cada cuenta
  usa su propia base local (`annie_<id>`) y carpeta de fotos
  (`photos_<id>`); la base anterior (`annie`) pasa a la primera cuenta que
  inicia sesión. Probado con pruebas; falta comprobar en Chrome y Android
  que al cambiar de cuenta no se ve el armario de la otra y que al volver
  siguen sus datos. Al eliminar una cuenta (pendiente) habrá que borrar
  también su base y fotos locales. Cuando exista la sincronización (Fase 4),
  revisar si conviene seguir guardando una copia por cuenta.

- [ ] **Distribución como APK (decidido 2026-12-07).** No se publicará en
  Google Play: solo APK para uso propio y quizá algunas personas. Falta
  compilarlo (requiere Android SDK) y crear una clave de firma propia
  (`.jks` + `key.properties`, ya ignorados por git) para que las
  actualizaciones se instalen encima.
- [ ] **Backend sin alojar (pospuesto 2026-12-07).** `dart_defines.json`
  apunta a `http://localhost:8000`, que en un teléfono no llega al PC: el
  análisis con IA y `/me` fallarían en el APK. Opciones: hosting gratuito con
  HTTPS (pospuesto por ahora) o la IP local del PC (misma Wi‑Fi, PC
  encendido, y Android bloquea `http://` en release salvo que se permita).
- [ ] **Antes de cada `git push`, revisar que no haya claves.** La clave de
  Gemini vive solo en `backend/.env` (ignorado; revisado 2026-12-07: ninguna
  clave en archivos ni en el historial). Nunca poner claves en la app
  Flutter: un APK se puede descompilar.
- [ ] **Límite del análisis en memoria.** `/api/v1/garments/analyze` ya
  exige sesión (con `SUPABASE_URL`) y limita 10 análisis por usuario y
  minuto, pero el contador vive en memoria de un solo proceso y cualquiera
  puede crear una cuenta. Antes de compartir el backend, valorar un límite
  diario por cuenta guardado en la base.
- [ ] **El análisis es síncrono y no se guarda.** El roadmap (Fase 5) pide
  análisis asíncrono con el resultado guardado en el servidor; depende de las
  Fases 3 y 4.
- [ ] **Decisiones sin tomar:** fechas, límites de carga, objetivos de
  latencia y política de imágenes (ver final del [ROADMAP](ROADMAP.md)).
- [ ] **Avisos de `flutter analyze`:** `package:flutter/material.dart` está
  obsoleto desde Flutter 3.47; migrar a `package:material_ui/material_ui.dart`
  cuando convenga (33 avisos, solo informativos).
