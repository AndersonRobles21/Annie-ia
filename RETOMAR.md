# ANNIE — Cómo retomar el proyecto

Sigue estos pasos cada vez que vuelvas al proyecto. El estado general, las
fases, lo hecho, lo que falta y las tecnologías están en el
[README](README.md).

Última actualización: 2026-12-07 (guía de fotos, armario por cuenta y zoom
del avatar).

## Paso 1 — Comprobar que todo sigue funcionando

En este PC Flutter está en la USB y **no** está en el PATH. Abre una ventana
CMD en la raíz del repositorio:

```bat
set PATH=D:\flutter-dev\flutter_windows_3.50.1-stable\flutter\bin;%PATH%
cd mobile
flutter pub get
flutter analyze
flutter test
```

`flutter test` debe terminar con «All tests passed!» (123 pruebas a 2026-12-07; 56 en el backend).
Si falla un archivo `test\tmp_*.dart`, es una prueba temporal de trabajo: no
cuenta, se puede borrar.
`flutter analyze` solo debe mostrar avisos informativos sobre
`material.dart`. Si algo falla, anótalo en
[docs/PENDIENTES.md](docs/PENDIENTES.md) antes de seguir.

Luego el backend, en otra ventana CMD desde la raíz:

```bat
call .venv\Scripts\activate.bat
python -m pytest
cd backend
python -m uvicorn app.main:app --reload
```

Abre `http://127.0.0.1:8000/health`; debe responder `{"status":"ok"}`.

## Paso 2 — Ver la app

No hay Android SDK en este PC, así que se prueba en Chrome (sin cámara). Con
el backend encendido, en la primera ventana (desde `mobile\`):

```bat
flutter run -d chrome --web-port 5000 --dart-define-from-file=dart_defines.json
```

`dart_defines.json` (ignorado por Git) trae `API_BASE_URL`, `SUPABASE_URL` y
`SUPABASE_PUBLISHABLE_KEY`. Sin las dos de Supabase la app no pide cuenta y el
análisis con IA responde «Inicia sesión».

## Paso 3 — Leer qué toca

1. [docs/PENDIENTES.md](docs/PENDIENTES.md): errores y tareas abiertas.
2. La sección **3. Qué falta** del [README](README.md).

## Paso 4 — Trabajar en este orden

Meta actual: **tener un APK instalable** para uso propio y unas pocas
personas (sin Google Play).

1. **Terminar de validar la Fase 3 en Chrome.** Ya comprobado: la cuenta se
   crea, inicia sesión y `/me` guarda el perfil. Falta:
   - iniciar sesión en otro navegador y ver que llegan nombre, estilo y
     colores y que se salta la bienvenida;
   - **un armario por cuenta:** cambiar de cuenta y ver que no aparece el
     armario de la otra, y al volver siguen sus prendas.
2. **Probar la IA con fotos reales:** desde la raíz, con el entorno
   activado: `python backend\scripts\probar_ia.py ruta\a\foto.jpg`. Si
   Google dice que el modelo está saturado o sin cuota, cambiar
   `GEMINI_MODEL` en `backend\.env`.
   - **Por hacer: cambio automático de modelo.** Que el backend
     ([gemini.py](backend/app/ai/gemini.py)) pruebe un modelo de respaldo
     (p. ej. `gemini-3.1-flash-lite`, configurable en `.env` como
     `GEMINI_FALLBACK_MODEL`) cuando el principal (`gemini-3.5-flash-lite`)
     responda 503 (saturado) o 429 (sin cuota), en vez de devolver error.
     **Por qué:** en las primeras pruebas (2026-12-07) 3 de 8 solicitudes
     fueron 503 y hubo que cambiar de modelo a mano. Cada modelo tiene su
     propia cuota gratuita (15 por minuto y 500 por día, compartidas por
     todos los usuarios porque la clave es una sola), así que el respaldo
     evita errores si el modelo está saturado o si varias personas cargan
     su armario a la vez. Añadir pruebas con `MockTransport` como las de
     `backend\tests\test_garment_analysis.py`.
3. **Revisar en Chrome lo nuevo:** la bienvenida de 5 pasos, el sombreado y
   la animación del avatar, el **avatar a pantalla completa** (editor del
   avatar → zoom con rueda o doble clic, «Ver cara»), la **guía de fotos**
   (Perfil → «Cómo fotografiar tus prendas») y las recomendaciones con «me
   gusta / no me gusta».
4. **Lo que se puede hacer sin teléfono antes del APK:**
   - pantalla «¿Olvidaste tu contraseña?» (`resetPasswordForEmail`);
   - confirmación de correo: la app no tiene enlace de vuelta; desactivar
     «Confirm email» en Supabase o configurar a dónde lleva el enlace;
   - ícono propio (el APK todavía usa el de Flutter);
   - decidir qué pasa con el armario local al cambiar de cuenta.
5. **Compilar el APK** (bloqueado: no hay Android SDK en este PC). Decidir
   dónde compilar: otra máquina con SDK, instalar Android Studio aquí
   (`D:\flutter-dev\android-studio-quail3-windows.exe`) como excepción, o
   en la nube. Luego:
   - crear la clave de firma (`.jks` + `android\key.properties`, ya
     ignorados por Git) y guardarla fuera de la USB; si se pierde, las
     actualizaciones no se instalan encima;
   - `flutter build apk --release --dart-define-from-file=dart_defines.json`;
   - probar en un teléfono real: que compile `PhotoProcessor.kt`, cámara y
     galería, peso de las fotos, que datos y sesión sobrevivan al cerrar la
     app; que la guía de fotos salga solo la primera vez; fotografiar un par
     de zapatos siguiendo la guía y ver que el recorte deje los dos; zoom del
     avatar con dos dedos.
6. **Backend accesible desde el teléfono (pospuesto).** `API_BASE_URL`
   apunta a `localhost`, que en el teléfono no llega al PC. Sin esto el APK
   funciona en local (armario, outfits, avatar, recomendaciones) pero fallan
   el análisis con IA y guardar el perfil. Opciones cuando toque: hosting
   gratuito con HTTPS, o la IP local del PC (misma Wi‑Fi y PC encendido;
   Android bloquea `http://` en release salvo que se permita).

## Paso 5 — Al terminar cada sesión

- Quitar de [docs/PENDIENTES.md](docs/PENDIENTES.md) lo que se resolvió y
  añadir lo nuevo.
- Actualizar la tabla **1. En qué fase vamos** del [README](README.md) si
  cambió el estado de una fase.
- Actualizar el orden de trabajo del Paso 4 de este archivo.
- Volver a pasar `flutter test` y `python -m pytest`.
- Recordar la regla: **solo tecnologías gratuitas** (sección 4 del README).
