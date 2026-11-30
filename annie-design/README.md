# ANNIE — Prototipo visual (HTML, CSS y JavaScript)

Prototipo navegable de la app ANNIE. Sirve como referencia visual y funcional
para implementar las pantallas en Flutter (`mobile/`). **No** forma parte de la
app ni se conecta a ningún servicio: no tiene autenticación real, base de
datos, Supabase ni IA.

## Cómo abrirlo

1. Abre `annie-design/index.html` con doble clic (Chrome, Edge o Firefox
   recientes). No necesita servidor, instalación ni conexión a internet.
2. Para verlo como un móvil, abre las herramientas de desarrollo (F12), activa
   la vista de dispositivo (Ctrl+Shift+M) y elige un ancho de unos 393 × 852.
3. En la bienvenida, crea una cuenta o inicia sesión con cualquier correo
   válido. Todo es de demostración.

Si prefieres un servidor local, desde la raíz del repositorio:

```bat
python -m http.server 8080 --directory annie-design
```

y abre `http://localhost:8080`. Ten en cuenta que los datos de `localStorage`
son distintos para `file://` y para `localhost`.

### Probarlo en tu celular

El prototipo está pensado para el teléfono. Para abrirlo en uno real, conectado
a la misma red Wi-Fi que el PC:

1. Desde la raíz del repositorio, en el PC:
   ```bat
   python -m http.server 8080 --bind 0.0.0.0 --directory annie-design
   ```
   Si Windows pregunta por el firewall, permite el acceso solo en redes
   privadas.
2. Averigua la IP local del PC con `ipconfig` (por ejemplo `192.168.1.20`).
3. En el navegador del teléfono abre `http://192.168.1.20:8080`.
4. Opcional: en Chrome para Android, menú ⋮ → «Agregar a la pantalla de
   inicio» para abrirlo a pantalla completa.

Cierra el servidor con Ctrl+C cuando termines.

### Modo revisión

Parámetros útiles para revisar pantallas sin pasar por el inicio de sesión:

| URL | Efecto |
|---|---|
| `index.html?preview=1#/wardrobe` | Inicia una sesión de demostración y abre el Armario |
| `index.html?preview=1&theme=dark#/home` | Fuerza el tema oscuro sin guardarlo |
| `index.html?preview=auth&theme=light#/register` | Pantallas de autenticación con tema forzado |

## Datos y persistencia

- Se parte de 14 prendas y 6 outfits ficticios
  ([`js/data/demo-data.js`](js/data/demo-data.js)).
- Los cambios (prendas, outfits, favoritos, calificaciones, perfil y tema) se
  guardan en el `localStorage` de este navegador.
- **Perfil → Restablecer datos de demostración** vuelve al estado inicial.
- Las fotos que agregues se reducen y comprimen localmente (unos 900 px en el
  lado largo) antes de guardarse. `localStorage` tiene un límite de unos 5 MB,
  así que caben pocas decenas de fotos.

## Estructura

```text
annie-design/
  index.html              estructura y orden de carga
  css/
    tokens.css            variables: color (claro/oscuro), tipografía, espacio, radios, sombras, movimiento
    base.css              reset, tipografía, estructura y responsive
    components.css        componentes reutilizables
    screens.css           composición específica de cada pantalla
  js/
    data/demo-data.js     catálogos y datos ficticios (solo datos)
    core/                 dom (utilidades), store (estado + localStorage), rules (reglas demo),
                          recommender (generador de outfits), photo (procesamiento local
                          de imágenes), router (rutas por hash)
    components/           icons, garment-art (ilustraciones), avatar, ui (componentes), overlays
    screens/              una pantalla por archivo
    app.js                arranque: tema, rutas, navegación y acciones globales
  DESIGN_SYSTEM.md        tokens, componentes y su equivalente en Flutter
  SCREEN_MAP.md           pantallas, componentes, interacciones y destino en Flutter
```

Se usan scripts clásicos bajo el espacio de nombres `Annie` (no módulos ES)
para que el prototipo funcione abriendo el archivo directamente: los
navegadores bloquean los módulos ES en `file://`.

## Qué es real y qué es simulado

| Real (local) | Simulado (etiquetado como demostración) |
|---|---|
| Navegación, filtros, búsqueda, favoritos, calificaciones, creación y edición de outfits, borrado y tema | Inicio de sesión, registro y recuperación (no hay servidor) |
| Selección de foto desde la galería o la cámara del dispositivo (`<input type="file">`) | Visor de «Cámara simulada» con prendas de ejemplo |
| Compresión de la foto y medición de brillo, resolución, nitidez aproximada y color dominante | «Análisis automático»: animación sin IA; las sugerencias de los ejemplos son datos fijos |
| Validación de formularios | Outfits «Sugeridos» (datos ficticios) |
| Puntuación y razones de compatibilidad con reglas simples ([`rules.js`](js/core/rules.js)) | «Tu calificación ajustará futuras sugerencias»: no hay aprendizaje |
| Sugerencia del día según el clima y el ánimo que eliges en Inicio | El clima no viene de un pronóstico: lo eliges tú |
| «Generar recomendación» en Crear outfit: completa el outfit con la mejor combinación de tu armario según las reglas ([`recommender.js`](js/core/recommender.js)) | No es IA: prueba combinaciones y las puntúa con reglas fijas |

## Limitaciones conocidas

- Las ilustraciones de prendas sustituyen a fotografías reales; la app usará
  las miniaturas guardadas en Storage.
- Los umbrales de calidad de foto (luz, nitidez) son heurísticos y no están
  calibrados con fotos de teléfonos reales.
- La serif de los títulos depende de las fuentes del sistema
  (`Palatino Linotype` o Georgia en Windows), así que puede variar entre
  equipos.
- No hay paginación: con 14 prendas no hace falta, pero la app sí la
  necesitará.
- Probado en Microsoft Edge (Chromium) en modo headless con un ancho de
  393 px. No se ha probado en un teléfono físico, ni en Safari o Firefox: los
  gestos (deslizar, botón Atrás) se verificaron por código, no con un dedo real.
