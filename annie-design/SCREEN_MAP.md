# ANNIE — Mapa de pantallas

Cada pantalla del prototipo es un módulo en `js/screens/` con `render(ctx)`
(presentación) y `mount(el, ctx)` (comportamiento). Los datos solo se leen y
escriben con `Annie.store`. La columna «Flutter» propone el destino dentro de
la estructura actual de `mobile/lib/features/`.

## Navegación

```text
Bienvenida (#/welcome) ──┬── Registro (#/register) ──┐
                         └── Inicio de sesión (#/login) ── Recuperar (#/forgot)
                                                     │
                     ┌───────────────────────────────┘ sesión de demostración
                     ▼
 ┌─────────── Navegación principal (barra inferior / riel) ───────────┐
 │ Inicio (#/home)   Armario (#/wardrobe)   [+]   Outfits (#/outfits)  Perfil (#/profile)
 └────────────────────────────────────────────────────────────────────┘
   Inicio ──► Detalle de prenda, Detalle de outfit, Crear outfit, Avatar, Armario (favoritos)
   Armario ──► Detalle de prenda (#/garment/:id) ──► Crear outfit (?with=) · Avatar (?garments=)
   [+] ──► Agregar prenda (#/add) ──► Detalle de prenda · Crear outfit (?with=)
   Outfits ──► Detalle de outfit (#/outfit/:id) ──► Editar (#/builder?id=) · Avatar (?outfit=)
   Outfits [FAB] ──► Crear outfit (#/builder) ⇄ Avatar (#/avatar?garments=)
```

- **Principales** (`layout: 'main'`): muestran la navegación principal.
- **Secundarias** (`layout: 'secondary'`): en móvil ocultan la barra inferior y
  tienen botón Volver; en escritorio el riel sigue visible.
- **Autenticación** (`layout: 'auth'`): sin navegación. Con sesión activa
  redirigen a Inicio.
- Las rutas privadas sin sesión redirigen a Bienvenida.

---

## A. Inicio — `#/home`

**Archivo:** [`js/screens/home.js`](js/screens/home.js) · **Flutter:** `features/home/presentation/home_screen.dart`

La pantalla está ordenada por prioridad: primero qué ponerse hoy, luego actuar,
luego consultar.

| Zona | Componentes | Datos |
|---|---|---|
| Encabezado | `pageHeader`, iniciales enlazadas a Perfil | `profile.name`, fecha actual |
| **¿Cómo es tu día?** | Dos filas de chips de un toque: clima (Calor, Templado, Lluvia, Frío) y ánimo (Calma, Energía, Confianza, Creatividad, Comodidad); «Borrar»; aviso de que el clima lo elige la persona | `getDayContext()` / `setDayContext()`; vale solo para hoy |
| **Para hoy** | Avatar con el outfit, nombre, ocasión, puntuación, «Elegido para: …», miniaturas, 2 razones (primero las del clima y el ánimo), «Ver outfit», «Otra idea», favorito, `demoBadge` | todos los outfits ordenados por reglas + contexto del día + calificación; «Otra idea» pasa al siguiente |
| Acciones rápidas | 4 accesos: Agregar prenda, Crear outfit, Mi avatar, Favoritos (no repiten la navegación principal) | — |
| Resumen | Tarjeta *hero* con 3 estadísticas, barra por categoría y leyenda enlazada al Armario filtrado (`?cat=`) | prendas, outfits y favoritos |
| Recientes | Carrusel de `garmentCard` (8) | `getGarments()` por fecha |
| Más ideas | Carrusel de `outfitCard` sin la sugerencia de «Para hoy» | outfits `origin: recommended` |
| Consejo | Tarjeta de consejo para fotos | — |

**Clima y ánimo:**
- Tocar un chip lo activa y tocarlo de nuevo lo quita. La sugerencia se
  recalcula al instante.
- Se guarda en las preferencias locales con la fecha de hoy; al día siguiente
  vuelve a estar vacío.
- El clima **no** se obtiene automáticamente. En la app real requerirá elegir
  un servicio meteorológico (llamado desde el backend) y pedir permiso de
  ubicación; queda pendiente en `docs/REQUIREMENTS.md`.
- El ánimo siempre lo indica la persona; la app nunca lo infiere.

**Interacciones:** «Otra idea» (actualiza la tarjeta y la lista), favoritos
(actualización en el sitio + snackbar) y navegación a cada destino. En
escritorio, «Para hoy» ocupa la columna izquierda, y las acciones y el resumen,
la derecha.

**Estados vacíos:** sin prendas y sin sugerencias.

## B. Armario — `#/wardrobe`

**Archivo:** [`js/screens/wardrobe.js`](js/screens/wardrobe.js) · **Flutter:** `features/wardrobe/presentation/wardrobe_screen.dart`

| Zona | Componentes |
|---|---|
| Encabezado | `pageHeader` con el número de prendas |
| Barra | `search-field` (con botón borrar) + botón «Filtros» con contador |
| Categorías | `chip-row`: Todas, Favoritas y 6 categorías con su número |
| Filtros activos | Chips rellenos (color, temporada, orden) con «×» para quitar cada uno |
| Resultados | Contador + «Limpiar filtros» + `grid-garments` |
| Hoja de filtros | Muestras de color (multi), chips de temporada (multi), segmentado de orden; pie «Limpiar» / «Ver N prendas» |

**Interacciones:**
- Búsqueda en vivo: sin distinguir acentos, en nombre, notas, categoría, tipo,
  colores y temporadas.
- Filtro por categoría y favoritas.
- Filtros de la hoja en borrador, con el número de resultados en vivo; se
  aplican al pulsar el botón.
- Orden por fecha o por nombre.
- Favoritos.
- Parámetros `?fav=1` y `?cat=<id>` (se aplican solo al llegar).

**Estados vacíos:** armario vacío (acción: Agregar prenda) y sin resultados
(acción: Limpiar filtros).

**Rendimiento en Flutter:** paginación por cursor (`docs/DATABASE.md`),
`GridView.builder` con miniaturas `thumb` y caché. Nunca se cargan originales
en la rejilla.

## C. Detalle de prenda — `#/garment/:id`

**Archivo:** [`js/screens/garment-detail.js`](js/screens/garment-detail.js) · **Flutter:** `features/wardrobe/presentation/garment_detail_screen.dart`

- **Medio:** grande y cuadrado (variante `display` en la app real).
- **Información:** etiquetas de categoría y tipo, nombre, fecha, y una tarjeta
  de atributos (colores, temporadas, ocasiones, notas).
- **Acciones:** «Crear outfit con esta prenda» (`#/builder?with=`) y «Ver en el
  avatar» (`#/avatar?garments=`).
- **Registro de la foto:** solo en prendas agregadas en el flujo; muestra la
  calidad medida y la etiqueta «Simulado».
- **En tus outfits:** lista de los outfits que la incluyen.
- **Barra superior:** favorito y eliminar.

**Eliminar:** diálogo de confirmación que indica cuántos outfits se verán
afectados. Los outfits que queden con menos de 2 prendas se eliminan. Después
aparece un snackbar con «Deshacer» durante 6 s, que restaura todo y vuelve al
detalle. El borrado de un outfit funciona igual.

**Estado:** prenda no encontrada.

## D. Agregar prenda — `#/add`

**Archivo:** [`js/screens/add-garment.js`](js/screens/add-garment.js) + [`js/core/photo.js`](js/core/photo.js) · **Flutter:** `features/add_garment/` (pantalla con pasos y un *notifier* de Riverpod)

| Paso | Contenido | Acciones |
|---|---|---|
| Origen | Opciones Cámara / Galería, 6 ejemplos, consejos | Abrir cámara simulada, elegir archivo o usar un ejemplo |
| Cámara (simulada) | Visor con guías de encuadre, prenda de ejemplo y etiqueta «Cámara simulada» | Disparador (con destello), galería, cambiar ejemplo, «Usar la cámara del dispositivo» (`capture`) |
| Vista previa | Imagen y lista de calidad (luz, resolución, nitidez) con tamaño original → comprimido | Repetir / Usar esta foto |
| Análisis | Imagen con línea de escaneo y 4 pasos animados; etiqueta «Simulado» | Automático (≈3 s) |
| Detalles | Miniatura, aviso de sugerencias, formulario | Guardar / Cambiar foto |
| Listo | Insignia de éxito y tarjeta de la prenda | Ver prenda, Crear outfit con ella, Agregar otra |

**Formulario:**

| Campo | Regla |
|---|---|
| Nombre | 2–40 caracteres |
| Categoría | 1, obligatoria |
| Tipo | 1, obligatorio; depende de la categoría |
| Colores | 1–3 |
| Temporada | Al menos 1; incluye el atajo «Todo el año» |
| Ocasión | Al menos 1 |
| Notas | Opcional, hasta 140 caracteres |

Al enviar con errores, la pantalla se desplaza y pone el foco en el primer
campo con error.

**Foto real (local):**
- Se reduce a 900 px en el lado largo y se comprime a JPEG 0,8.
- Se mide el brillo medio, una nitidez aproximada (varianza del laplaciano) y
  el color dominante del centro, que se convierte en la sugerencia de color.
- Se rechazan los archivos que no son imagen y los de más de 15 MB.
- Si `localStorage` está lleno, se muestra un error recuperable.

**En Flutter:** compresión en el dispositivo (variantes `display` y `thumb`),
comprobaciones locales de calidad y subida directa a Storage, seguida del
análisis asíncrono real ([`docs/ARCHITECTURE.md`](../docs/ARCHITECTURE.md)).
El paso «Análisis» mostrará el estado real del trabajo de análisis.

## E. Outfits — `#/outfits`

**Archivo:** [`js/screens/outfits.js`](js/screens/outfits.js) · **Flutter:** `features/outfits/presentation/outfits_screen.dart`

- **Pestañas:** segmentado con Todos / Sugeridos / Míos / Favoritos (también
  con `?tab=`).
- **Rejilla:** `grid-outfits` de `outfitCard`. En Sugeridos se añade la
  etiqueta de demostración.
- **FAB:** «Crear outfit».

**Interacciones:** cambiar de pestaña sin recargar y marcar favoritos (en la
pestaña Favoritos la lista se actualiza al instante).

**Estados vacíos:** uno por pestaña, con la acción Crear outfit.

## F. Detalle de outfit — `#/outfit/:id`

**Archivo:** [`js/screens/outfit-detail.js`](js/screens/outfit-detail.js) · **Flutter:** `features/outfits/presentation/outfit_detail_screen.dart`

| Zona | Componentes |
|---|---|
| Visual | Collage o avatar (segmentado «Composición / Avatar») |
| Información | Origen («Sugerido (demo)» / «Creado por ti»), ocasión, nombre, prendas y fecha |
| Calificación | `ratingInput` y texto de respuesta |
| «¿Por qué funciona?» | `demoBadge`, puntuación de 0 a 100 con barra y lista de razones (✓ positivas, ⚠ avisos) |
| Prendas | Lista enlazada a cada detalle |
| Barra superior | Favorito, editar (`#/builder?id=`), eliminar |

**Explicación:** se calcula con [`js/core/rules.js`](js/core/rules.js), que
combina silueta completa, armonía de color (neutros frente a acentos),
temporada compartida, adecuación a la ocasión y colores favoritos del perfil.
Si en Inicio se eligió clima o ánimo, se suman sus reglas y aparecen primero y
resaltadas, con el texto «Teniendo en cuenta tu día: …».

- **Clima:** usa los rasgos de cada tipo de prenda (`artTraits`: abriga,
  fresca, resiste la lluvia, se moja, estructurada, cómoda). Frío pide una capa
  de abrigo, calor penaliza el abrigo, lluvia evita los tenis de lona.
- **Ánimo:** solo suma, nunca penaliza. Calma → paleta neutra; Energía → algún
  color; Confianza → piezas estructuradas; Creatividad → contrastes; Comodidad
  → prendas cómodas.
- **Puntuación:** se normaliza sobre el máximo posible, así el contexto cambia
  el orden pero no infla la nota.
No es IA y siempre se etiqueta como demostración. En la fase 5 se sustituirá
por las reglas y el ranking del backend.

## G. Crear / editar outfit — `#/builder`

**Archivo:** [`js/screens/builder.js`](js/screens/builder.js) · **Flutter:** `features/outfits/presentation/outfit_builder_screen.dart`

**Variantes de ruta:** `#/builder`, `?with=<prenda>` (con esa prenda ya
elegida) y `?id=<outfit>` (edición).

| Zona | Componentes |
|---|---|
| Vista previa | Avatar en vivo, puntuación y 3 razones principales (demo) |
| Generar | Botón «Generar recomendación» / «Otra opción» y una línea de ayuda que menciona el clima y el ánimo del día si se eligieron |
| Huecos | Arriba, Abajo, Vestido, Abrigo (opcional), Calzado, Accesorio (opcional): «Elegir», o miniatura con «Cambiar» y «Quitar» |
| Selector | Hoja con la rejilla de prendas de la categoría; la elegida queda marcada |
| Formulario | Nombre (2–40) y ocasión (chips de selección única) |
| Pie fijo | «Avatar» (conserva el borrador) y «Guardar outfit» |

**Generar recomendación** ([`js/core/recommender.js`](js/core/recommender.js)):
- Botón encima de los huecos. Completa **solo los huecos vacíos** y respeta las
  prendas elegidas a mano. Sin nada elegido, arma un outfit completo.
- Prueba las combinaciones del armario (parte principal + abrigo opcional +
  calzado + accesorio opcional) y las ordena con `rules.explain`, incluidos el
  clima y el ánimo del día. Desempata por favoritos y por menos prendas.
- Las prendas añadidas llevan la etiqueta «Sugerida». Cambiar o quitar una la
  convierte en elección manual, que se respeta en la siguiente propuesta.
- Pulsar de nuevo («Otra opción») recorre propuestas con distinta parte
  principal o calzado. Un snackbar indica «Propuesta N de M».
- Si el nombre está vacío, sugiere «<Ocasión> con <prenda>»; escribir a mano
  desactiva la sugerencia.
- Si no es posible completar (por ejemplo, sin calzado ni partes de abajo),
  avisa con la acción «Agregar».
- Es búsqueda exhaustiva con reglas, no IA. En la app real será un servicio
  del backend (fase 5), que deberá podar candidatos en armarios grandes.

**Reglas:**
- El vestido sustituye a la parte de arriba y a la de abajo, y viceversa (se
  avisa con un snackbar).
- Para guardar hacen falta 2 prendas o más y una silueta completa.

**Estado vacío:** la hoja de una categoría sin prendas ofrece «Agregar prenda».

## H. Avatar — `#/avatar`

**Archivo:** [`js/screens/avatar.js`](js/screens/avatar.js) + [`js/components/avatar.js`](js/components/avatar.js) · **Flutter:** `features/avatar/presentation/avatar_screen.dart`

- **Parámetros:** `?outfit=<id>` o `?garments=<id,id>` (selección actual).
- **Escenario:** avatar grande y aviso obligatorio sobre la representación
  ilustrativa.
- **Selector de look:** carrusel de collages, con la selección actual primero.
- **Tono de piel:** 4 muestras; se guarda en el perfil.
- **Prendas en el avatar:** lista enlazada y acceso al outfit o a Crear outfit.

## I. Perfil — `#/profile`

**Archivo:** [`js/screens/profile.js`](js/screens/profile.js) · **Flutter:** `features/profile/presentation/profile_screen.dart`

- **Tarjeta de usuario:** iniciales, nombre, correo, «Miembro desde» y 4
  estadísticas. El botón de edición abre una hoja con el nombre validado.
- **Apariencia:** segmentado Claro / Oscuro / Sistema. Se aplica al instante y
  se guarda; «Sistema» sigue el ajuste del dispositivo.
- **Tu estilo:** chips múltiples, que se guardan al instante.
- **Colores favoritos:** muestras múltiples que alimentan las reglas de
  explicación.
- **Opciones:** «Acerca del prototipo» (hoja), «Restablecer datos de
  demostración» (con confirmación) y «Cerrar sesión» (con confirmación).

## J. Autenticación

**Archivo:** [`js/screens/auth.js`](js/screens/auth.js) · **Flutter:** `features/auth/` con Supabase Auth (fase 2)

| Pantalla | Ruta | Campos y validación |
|---|---|---|
| Bienvenida | `#/welcome` | *Hero* con avatar y prendas, 3 beneficios, botones Crear cuenta y Ya tengo cuenta |
| Inicio de sesión | `#/login` | Correo (formato) y contraseña (obligatoria, con mostrar/ocultar); enlace de recuperación |
| Registro | `#/register` | Nombre (≥ 2), correo, contraseña (≥ 8 y un número), confirmación (igual) y términos |
| Recuperar | `#/forgot` | Correo, y después un estado «Revisa tu correo» con aviso de que no se envía nada |

- Durante el envío, el botón muestra un indicador de carga de unos 0,7 s.
- La sesión de demostración guarda solo el correo y la fecha; **nunca la
  contraseña**.
- En el formulario compacto, el *hero* se reduce a la marca (móvil) y ocupa la
  columna izquierda en escritorio.

---

## Del store al backend (orientativo)

Los nombres de endpoint son ilustrativos y se confirmarán en cada fase
(`docs/ARCHITECTURE.md`). El prototipo no llama a ninguna API.

| `Annie.store` | Futuro en Flutter / backend |
|---|---|
| `getGarments()` | Listado paginado por cursor de prendas del usuario |
| `getGarment(id)` | Detalle de prenda |
| `addGarment()` | Borrador, subida a Storage, confirmación y análisis asíncrono |
| `toggleGarmentFavorite()` | Actualización parcial de la prenda |
| `deleteGarment()` | Borrado coordinado de metadatos y archivos |
| `getOutfits()` / `saveOutfit()` / `deleteOutfit()` | CRUD de `outfits` + `outfit_items` |
| `rateOutfit()` | `outfit_feedback` |
| `updateProfile()` | `profiles` / `user_preferences` |
| `startSession()` / `endSession()` | Supabase Auth (`supabase_flutter`) |
| `getPrefs().theme` | Preferencia local del dispositivo (no requiere backend) |
