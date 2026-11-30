# ANNIE — app móvil

App Flutter de ANNIE, con Android como plataforma prioritaria. Instrucciones de
ejecución, configuración (`--dart-define`) y firma de release en el
[README principal](../README.md); arquitectura en
[docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md).

## Estructura

```text
lib/
  main.dart                 arranque y ProviderScope (Riverpod)
  app/                      MaterialApp y rutas
  core/config/              configuración pública vía --dart-define
  core/theme/               tema Material 3 y tokens de diseño
  core/widgets/             widgets compartidos
  features/<funcionalidad>/ pantallas y lógica por funcionalidad
```
