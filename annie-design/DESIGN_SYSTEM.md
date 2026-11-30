# ANNIE — Sistema de diseño

Referencia visual del prototipo `annie-design/` para la implementación en
Flutter (`mobile/`). Todos los valores salen de [`css/tokens.css`](css/tokens.css):
si un valor no está allí, no forma parte del sistema.

## 1. Principios

| Principio | Cómo se aplica |
|---|---|
| **La prenda es protagonista** | Fotos grandes, fondos teñidos con el color de la prenda y poco cromo alrededor. |
| **Elegancia tranquila** | Serif solo en títulos; superficies cálidas; un único color de marca (ciruela) y acentos suaves. |
| **Organización visible** | Conteos, chips de filtro con número y estados vacíos que explican qué hacer. |
| **Cercanía** | Tuteo, saludo por nombre y mensajes breves en positivo. |
| **Honestidad** | Todo lo simulado lleva la etiqueta ámbar «Demostración». El avatar no promete talla ni ajuste. |
| **Simplicidad** | Una acción principal por pantalla (botón relleno) y las secundarias en tonal o con contorno. |

## 2. Color

### Marca (igual en ambos temas)

| Token | Valor | Uso |
|---|---|---|
| `--brand-purple` | `#6B3FA0` | Color semilla y primario en claro |
| `--brand-purple-dark` | `#43265F` | Superficie *hero* y texto sobre lavanda |
| `--brand-lavender` | `#EDE5F5` | Contenedor primario en claro |
| `--brand-warm` | `#FAF8F5` | Fondo de la app en claro |
| `--brand-white` | `#FFFFFF` | Superficies (tarjetas, hojas) |
| `--brand-ink` | `#29252D` | Texto principal en claro |
| `--brand-line` | `#EAE5EB` | Bordes |

### Semánticos (claro → oscuro)

| Token | Claro | Oscuro | Rol de Flutter (`ColorScheme`) |
|---|---|---|---|
| `--color-bg` | `#FAF8F5` | `#141117` | `surface` (fondo del `Scaffold`) |
| `--color-surface` | `#FFFFFF` | `#1D1921` | `surfaceContainerLowest` / tarjetas |
| `--color-surface-2` | `#F5F1F8` | `#252029` | `surfaceContainer` |
| `--color-surface-3` | `#EEE8F3` | `#2F2934` | `surfaceContainerHigh` |
| `--color-text` | `#29252D` | `#F0EBF3` | `onSurface` |
| `--color-text-muted` | `#6B6570` | `#B8AFBF` | `onSurfaceVariant` |
| `--color-text-subtle` | `#8F8895` | `#8D8494` | `outline` |
| `--color-border` | `#EAE5EB` | `#342D3A` | `outlineVariant` |
| `--color-primary` | `#6B3FA0` | `#C7A8EE` | `primary` |
| `--color-on-primary` | `#FFFFFF` | `#2A1640` | `onPrimary` |
| `--color-primary-container` | `#EDE5F5` | `#43265F` | `primaryContainer` |
| `--color-on-primary-container` | `#43265F` | `#EDE5F5` | `onPrimaryContainer` |
| `--color-hero` | `#43265F` | `#2C1A3F` | `ThemeExtension` (`AnnieColors.hero`) |
| `--color-favorite` | `#C2416B` | `#F08AA8` | `AnnieColors.favorite` |
| `--color-rating` | `#D49A1F` | `#F0BE52` | `AnnieColors.rating` |
| `--color-success` / `-container` | `#2E7D5B` / `#E3F2EA` | `#7FCBA4` / `#1E3A2D` | `AnnieColors.success*` |
| `--color-warning` / `-container` | `#9A6A12` / `#FBF0D9` | `#F0C06A` / `#3A2E17` | `AnnieColors.warning*` (etiqueta «Demostración») |
| `--color-danger` / `-container` | `#B3261E` / `#FBE4E2` | `#F2A49E` / `#4A1F1C` | `error` / `errorContainer` |

**Recomendación para Flutter:** mantener `ColorScheme.fromSeed(seedColor: #6B3FA0)`,
que ya usa [`app_theme.dart`](../mobile/lib/core/theme/app_theme.dart), y
sobrescribir con `copyWith` solo los roles de la tabla cuyo valor generado se
aleje mucho del prototipo (fondo cálido `#FAF8F5`, `primary` oscuro `#C7A8EE`).
Los colores que no existen en `ColorScheme` (hero, favorito, calificación,
estados, categorías) van en una `ThemeExtension<AnnieColors>`.

### Categorías de prenda

Se usan en etiquetas (texto del color + fondo al 14 % en claro y al 20 % en
oscuro) y en la barra de distribución de Inicio.

| Categoría | Claro | Oscuro |
|---|---|---|
| Partes de arriba (`tops`) | `#7B52B3` | `#C3A4EC` |
| Partes de abajo (`bottoms`) | `#366C8F` | `#8EC1E2` |
| Vestidos (`dresses`) | `#B0563A` | `#EDA58C` |
| Abrigos (`outerwear`) | `#8A6532` | `#DDB77E` |
| Calzado (`shoes`) | `#4E6B4A` | `#A8C9A2` |
| Accesorios (`accessories`) | `#A8436A` | `#F0A0BE` |

### Colores de prenda (catálogo)

Están definidos en [`js/data/demo-data.js`](js/data/demo-data.js)
(`Annie.catalog.colors`) y son datos, no tokens: Negro, Blanco, Beige, Camel,
Gris, Azul marino, Denim, Verde oliva, Burdeos, Terracota, Mostaza, Rosa y
Lavanda. Los marcados `light: true` llevan iconos oscuros encima.

## 3. Tipografía

| Token / clase | Tamaño | Peso | Familia | Uso | Flutter `TextTheme` |
|---|---|---|---|---|---|
| `.display` | 34 px | 600 | Serif | Título de pantalla principal | `displaySmall` |
| `.headline` | 28 px | 600 | Serif | Título de detalle o de formulario | `headlineMedium` |
| `.title-lg` | 22 px | 600 | Sans | Títulos de tarjeta grandes | `titleLarge` |
| `.title-md` | 17 px | 600 | Sans | Encabezados de sección | `titleMedium` |
| `.title-sm` | 15 px | 600 | Sans | Subtítulos y nombres | `titleSmall` |
| cuerpo | 15 px | 400 | Sans | Texto general | `bodyLarge` |
| `.body-sm` | 13 px | 400 | Sans | Ayudas y metadatos | `bodyMedium` |
| `.label` | 12 px | 600, mayúsculas, +6 % | Sans | Etiquetas de sección | `labelSmall` |

- **Serif de títulos:** la pila del sistema (`Iowan Old Style`, `Palatino
  Linotype`, Georgia). Para Flutter conviene empaquetar una serif con licencia
  abierta en `assets/fonts` (decisión pendiente) para que se vea igual en todos
  los Android.
- **Sans:** Roboto en Android, que es la fuente por defecto de Flutter.
- El interlineado es 1.2 en títulos y 1.45 en cuerpo.

## 4. Espaciado, radios y sombras

**Espaciado (base 4):** `4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 48`
(`--space-1` … `--space-12`).

El margen lateral (`--gutter`) es de 16 px en móvil, 24 px en tablet y 32 px
en escritorio.

**Radios:**

| Token | Valor | Uso |
|---|---|---|
| `--radius-sm` | 8 | Iconos de razón, foco |
| `--radius-md` | 12 | Campos, miniaturas de lista, snackbar |
| `--radius-lg` | 16 | Tarjetas de prenda, chips de acceso rápido, FAB |
| `--radius-xl` | 24 | Hoja inferior, tarjetas *hero*, medios de detalle |
| `--radius-2xl` | 32 | Borde inferior del *hero* de bienvenida |
| `--radius-full` | 999 | Botones, chips, búsqueda |

> **Inconsistencia con Flutter:** `mobile/lib/core/theme/app_theme.dart` define
> `AppRadius.md = 16` y `AppRadius.lg = 24`, mientras que aquí `md` vale 12 y
> `lg` 16. Antes de migrar las pantallas conviene alinear los nombres:
> agregar `sm = 8`, `md = 12`, `lg = 16`, `xl = 24` y actualizar los usos
> actuales (`FilledButton` y `CardThemeData` usan `md`, y `EmptyState` usa
> `lg`). `AppSpacing` (4/8/16/24/32) sí coincide con los tokens.

**Sombras** (tinte ciruela en claro, negro en oscuro): `--shadow-1` reposo,
`--shadow-2` elevación media y `--shadow-3` FAB, hojas y diálogos. En Flutter
corresponden aproximadamente a elevaciones 1, 3 y 6 con
`shadowColor: Color(0x2943265F)`.

## 5. Movimiento

| Token | Valor | Uso |
|---|---|---|
| `--duration-short` | 150 ms | Pulsación, hover y cambio de color |
| `--duration-medium` | 260 ms | Entrada de pantalla, hoja y snackbar |
| `--duration-long` | 420 ms | Confirmaciones (insignia de éxito) |
| `--ease-standard` | `cubic-bezier(0.2, 0, 0, 1)` | `Curves.easeOutCubic` / `Easing.standard` |
| `--ease-emphasized` | `cubic-bezier(0.3, 0, 0, 1.15)` | `Easing.emphasizedDecelerate` |

Con `prefers-reduced-motion` se desactivan todas las animaciones. En Flutter
se consulta `MediaQuery.disableAnimationsOf(context)`.

## 6. Componentes

Cada componente es una función en [`js/components/ui.js`](js/components/ui.js)
o un bloque en [`css/components.css`](css/components.css).

| Prototipo | Flutter | Notas |
|---|---|---|
| `appBar()` | `AppBar` / `SliverAppBar` | Fondo translúcido con desenfoque; botón Volver con fallback. |
| `pageHeader()` | Encabezado propio (`Column`) | Antetítulo (`bodyMedium`, `onSurfaceVariant`) y título serif. |
| `.nav` (inferior) | `NavigationBar` | 4 destinos + botón central «Agregar» con etiqueta visible (no es un destino). |
| `.nav` (≥1024 px) | `NavigationRail` | Marca arriba, botón Agregar como FAB del riel. |
| `.btn--filled` | `FilledButton` | Una por pantalla; alto 48. |
| `.btn--tonal` | `FilledButton.tonal` | Acciones secundarias. |
| `.btn--outlined` | `OutlinedButton` | Alternativas («Repetir», «Limpiar»). |
| `.btn--text` | `TextButton` | Enlaces de sección. |
| `.btn--danger` | `FilledButton` con `errorContainer` | Confirmaciones destructivas. |
| `.icon-btn` | `IconButton` | Área táctil de 48 px. |
| `favButton()` | `IconButton` con `isSelected` | `aria-pressed` → `Semantics(toggled:)`. |
| `.fab` | `FloatingActionButton.extended` | Solo en Outfits («Crear outfit»). |
| `chip()` filtro | `FilterChip` | Muestra el número de elementos. |
| `chip()` `role=radio` | `ChoiceChip` | Categoría, tipo y ocasión. |
| `.segmented` | `SegmentedButton` | Pestañas de Outfits, orden, tema y vista. |
| `.search-field` | `SearchBar` | Botón de borrar visible solo con texto. |
| `field()` | `TextFormField` | Error debajo con icono; `aria-invalid`. |
| `swatch()` | Widget propio `ColorSwatchToggle` | 40 px; anillo primario al seleccionar. |
| `garmentMedia()` | `CachedNetworkImage` de la miniatura | Fondo teñido con el color principal mientras carga. |
| `garmentCard()` | Widget propio `GarmentCard` | Medio 4:5, nombre en 1 línea y meta «Categoría · Color». |
| `collage()` | Widget propio `OutfitCollage` | Rejilla 2×2; con 3 prendas la primera ocupa 2 filas. |
| `outfitCard()` | Widget propio `OutfitCard` | Collage + nombre + ocasión + estrellas. |
| `ratingInput()` | Widget propio `RatingBar` | 5 botones de 40 px; repetir la misma estrella la quita. |
| `emptyState()` | `EmptyState` (ya existe en `core/widgets/`) | Agregar el parámetro `action`. |
| `demoBadge()` | Widget propio `DemoBadge` | Obligatorio en todo contenido simulado. |
| `notice()` | Widget propio `InlineNotice` | Variantes `info`, `warning` y `success`. |
| `Annie.overlay.sheet()` | `showModalBottomSheet` (móvil) / `showDialog` (≥600) | Con asa, título, cuerpo con scroll y pie fijo. |
| `Annie.overlay.confirm()` | `AlertDialog` | Botón destructivo con `errorContainer`. |
| `Annie.toast()` | `SnackBar` | Con acción opcional; 3,2 s. |
| `.stepper` | Widget propio (no `Stepper`) | Tres segmentos horizontales: Foto, Análisis y Detalles. |
| `Annie.art.garment()` | Solo para el prototipo | En la app real se muestra la miniatura `thumb`. |
| `Annie.art.avatar()` | `CustomPainter` por capas | Mismo orden de capas; ver §8. |

## 7. Iconos

El prototipo usa trazos propios de 24 px ([`icons.js`](js/components/icons.js)).
En Flutter se usarán Material Symbols Outlined:

| Prototipo | Material | Prototipo | Material |
|---|---|---|---|
| `home` | `home` | `hanger` | `checkroom` |
| `sparkles` | `auto_awesome` | `user` | `person` |
| `plus` | `add` | `search` | `search` |
| `sliders` | `tune` | `heart` | `favorite` / `favorite_border` |
| `star` | `star` / `star_border` | `camera` | `photo_camera` |
| `image` | `photo_library` | `person` | `accessibility_new` |
| `swap` | `swap_horiz` | `bulb` | `lightbulb` |
| `palette` | `palette` | `alert` | `warning_amber` |
| `info` | `info` | `trash` | `delete_outline` |
| `edit` | `edit` | `logout` | `logout` |
| `contrast` | `contrast` | `grid` | `grid_view` |
| `sun` | `wb_sunny` | `cloud` | `cloud` |
| `rain` | `rainy` | `snow` | `ac_unit` |

## 8. Avatar 2D

- Es una figura estilizada sin rasgos faciales, en `viewBox 0 0 200 400`.
- **Orden de capas:** sombra → pelo (detrás) → cuello → cabeza → flequillo →
  brazos → piernas → capa base neutra → abajo → arriba (o vestido) → abrigo →
  bufanda → calzado → bolso.
- Hay una prenda por capa. El vestido sustituye a la parte de arriba y a la de
  abajo.
- Cuando falta una prenda principal se ve la capa base lavanda, para que la
  ausencia sea visible y no parezca un error.
- Hay cuatro tonos de piel (`avatarSkinTones`) que se guardan en el perfil.
- **Texto obligatorio:** «Representación ilustrativa en 2D: muestra colores y
  tipos de prenda, no talla, medidas ni ajuste real.»

## 9. Responsive

| Tamaño (Material) | Ancho | Navegación | Rejilla de prendas |
|---|---|---|---|
| Compacto | < 600 | `NavigationBar` inferior; se oculta en pantallas secundarias | 2 columnas |
| Medio | 600–1023 | `NavigationBar`; las hojas pasan a diálogo centrado | 3 (4 desde 900) |
| Expandido | ≥ 1024 | `NavigationRail` fijo | 4 (5 desde 1280) |

A partir de 900 px, Detalle, Crear outfit, Avatar y Perfil pasan a dos
columnas, con la columna visual fija (*sticky*).

## 10. Celular primero

ANNIE es una app para celular. Todo se diseña y se prueba primero a 393 × 852;
tablet y escritorio son adaptaciones.

| Regla | Prototipo | Flutter |
|---|---|---|
| Botón Atrás de Android cierra hojas y diálogos antes de cambiar de pantalla | `history.pushState` al abrir una capa | Comportamiento nativo de `showModalBottomSheet` / `PopScope` |
| Deslizar hacia abajo cierra la hoja inferior | Arrastre desde el asa o el encabezado (umbral 120 px o 25 %) | `showModalBottomSheet(enableDrag: true, showDragHandle: true)` |
| Sin efectos que dependan del cursor | `:hover` solo dentro de `@media (hover: hover)`; al tocar hay respuesta con `:active` | `InkWell` / *ripple* de Material |
| Campos de texto de 16 px o más | Evita el zoom automático al escribir | `TextTheme.bodyLarge` en campos |
| Sin retardo de doble toque | `touch-action: manipulation` | No aplica |
| El teclado no tapa las acciones | `interactive-widget=resizes-content` + barra de acciones fija | `Scaffold(resizeToAvoidBottomInset: true)` |
| Zonas seguras (muesca, barra de gestos) | `env(safe-area-inset-*)` | `SafeArea` |
| Deshacer en lugar de pedir confirmación dos veces | Snackbar «Deshacer» tras borrar | `SnackBar(action:)` |

## 11. Accesibilidad

- Las áreas táctiles miden 44 px como mínimo: botones 48, estrellas 48,
  muestras de color 44, chips 40 de alto con separación de 8.
- Cada icono sin texto tiene `aria-label`. En Flutter se usa `tooltip` o
  `Semantics(label:)`.
- Los estados se exponen con `aria-pressed`, `aria-checked` y `aria-current`.
  En Flutter equivalen a `Semantics(selected:, toggled:)`.
- El foco es visible (anillo de 3 px). Las hojas atrapan el foco y se cierran
  con Escape.
- Los errores de formulario se anuncian (`aria-invalid` + texto) y el foco va
  al primer campo con error.
- El texto principal sobre el fondo supera 4.5:1 en ambos temas. La etiqueta
  ámbar «Demostración» usa texto oscuro sobre crema en claro y claro sobre
  marrón en oscuro.

## 12. Redacción

- Español neutro con tuteo, frases cortas y verbos de acción en los botones
  («Guardar prenda», «Crear outfit»).
- Los estados vacíos explican la causa y ofrecen la siguiente acción.
- Lo simulado siempre se dice: «Análisis simulado», «Sugerencias de
  demostración» o «Reglas de demostración, no IA».
