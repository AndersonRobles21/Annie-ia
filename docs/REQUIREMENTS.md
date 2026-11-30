# ANNIE — Requisitos iniciales

## Plataforma y tecnologías

- Aplicación Flutter/Dart para Android, con Riverpod para el estado y Dio para
  HTTP (Dio se incorpora en la fase 2).
- API Python/FastAPI con esquemas Pydantic y rutas de negocio bajo `/api/v1`.
- SQLAlchemy y Alembic sobre PostgreSQL de Supabase (desde la fase 2).
- Supabase Auth en la app con verificación de JWT en el backend; Supabase
  Storage privado con RLS y subida directa desde la app. Todavía no integrados.
- DeepSeek (`deepseek-flash`) como proveedor inicial de IA, detrás de una capa
  de abstracción del backend.
- Pruebas móviles con Flutter Test y backend con Pytest.

## Requisitos transversales

- Configuración por entorno; ningún secreto ni clave privada en el cliente móvil
  ni en el repositorio.
- Mantener aislados los datos y archivos de cada usuario cuando se incorporen
  autenticación y almacenamiento.
- Paginar listados y cargar imágenes de manera progresiva para armarios de
  cientos de prendas.
- No llamar a un proveedor de IA cada vez que se abra el armario.
- Mostrar errores recuperables y estados de carga en las operaciones de red.

## Alcance entregado en fase 1

- App Flutter con identidad ANNIE, tema Material 3 claro/oscuro, navegación
  inferior (Armario, Outfits, Perfil) con estados vacíos y estructura por
  funcionalidades.
- Android: permiso `INTERNET`, HTTP sin TLS solo en depuración y firma de
  release mediante `key.properties` (sin claves de depuración).
- Aplicación FastAPI con `GET /health`.
- Configuración inicial de Pydantic Settings y clase base de SQLAlchemy.
- Plantilla `.env.example`, dependencias del backend y pruebas de salud.
- Sin autenticación, base de datos real, integración Supabase, IA ni funciones
  completas del armario.

## Requisitos por confirmar antes de una beta

- Flujo de registro y recuperación de cuenta.
- Consentimiento, retención y eliminación de fotografías.
- Límites de archivos y formatos de imagen admitidos.
- Categorías de prendas, filtros y paginación del armario.
- Calidad y explicación esperadas de las recomendaciones.
- Alcance visual y opciones del avatar.
- Costos, condiciones de uso y retención de datos de DeepSeek; salida JSON con
  imágenes.
- Conservar o no la foto original además de las variantes comprimidas.
- Clima en las recomendaciones: el prototipo (`annie-design/`) lo pide de forma
  manual. Obtenerlo automáticamente requiere elegir un proveedor meteorológico
  (consultado desde el backend), pedir permiso de ubicación y definir qué pasa
  si se deniega (volver a la elección manual).
- Estado de ánimo: lo indica siempre la persona; no se infiere.
