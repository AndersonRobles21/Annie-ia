import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';

/// Ajuste que recuerda que el usuario ya vio la guía de fotos.
const photoGuideSeenSettingKey = 'photo_guide_seen';

/// Muestra la guía la primera vez que el usuario va a fotografiar una prenda.
/// Las siguientes veces no hace nada (sigue disponible en Perfil y en el
/// enlace «¿Cómo tomar la foto?» del formulario).
Future<void> showPhotoGuideOnce(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(annieRepositoryProvider);
  if (await repository.getSetting(photoGuideSeenSettingKey) != null) return;
  if (!context.mounted) return;
  await showPhotoGuide(context);
  await repository.setSetting(
    photoGuideSeenSettingKey,
    DateTime.now().toIso8601String(),
  );
}

/// Mini tutorial de cómo fotografiar prendas y calzado.
Future<void> showPhotoGuide(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => const PhotoGuideSheet(),
);

class _GuidePage {
  const _GuidePage({
    required this.icon,
    required this.title,
    required this.intro,
    required this.tips,
  });

  final IconData icon;
  final String title;
  final String intro;
  final List<String> tips;
}

const _pages = [
  _GuidePage(
    icon: Icons.wb_sunny_outlined,
    title: 'Luz y fondo',
    intro: 'ANNIE recorta el fondo sola si es liso, así tu prenda se ve limpia en el armario.',
    tips: [
      'Usa luz natural, cerca de una ventana. Evita el flash.',
      'Pon la prenda sobre un fondo liso: una cama tendida, una sábana, el piso o una pared.',
      'Que el fondo contraste con la prenda: ropa clara sobre fondo oscuro y al revés.',
      'Evita sombras fuertes; si salen, cambia de ángulo o de lugar.',
    ],
  ),
  _GuidePage(
    icon: Icons.checkroom_outlined,
    title: 'Ropa',
    intro: 'Camisetas, pantalones, vestidos, abrigos…',
    tips: [
      'Extiende la prenda bien estirada, sin arrugas ni pliegues.',
      'Toma la foto desde arriba, con el celular paralelo a la prenda.',
      'Que salga completa: deja un pequeño margen en todos los bordes.',
      'Una sola prenda por foto, sin ganchos ni otras cosas alrededor.',
    ],
  ),
  _GuidePage(
    icon: Icons.hiking_outlined,
    title: 'Zapatos',
    intro: 'Sí, también puedes fotografiar tu calzado. Así se ve mejor:',
    tips: [
      'Pon el par junto, de lado, mostrando el costado exterior. Un zapato un poco adelante del otro.',
      'Ponlos en el piso o sobre una sábana lisa, con espacio libre alrededor.',
      'Toma la foto un poco desde arriba (en diagonal), no de frente al piso.',
      'Sin pies dentro ni calcetines a la vista; acomoda los cordones.',
      'Para zapatos blancos usa un fondo oscuro; para negros, uno claro.',
    ],
  ),
  _GuidePage(
    icon: Icons.task_alt,
    title: 'Revisa antes de guardar',
    intro: 'Después de la foto, ANNIE sugiere tipo, colores y temporada.',
    tips: [
      'Revisa las sugerencias: puedes cambiar cualquier dato.',
      'Si te avisa que la foto está oscura o borrosa, tómala de nuevo.',
      'También puedes elegir una foto de tu galería.',
      'Vuelve a ver esta guía cuando quieras desde Perfil.',
    ],
  ),
];

class PhotoGuideSheet extends StatefulWidget {
  const PhotoGuideSheet({super.key});

  @override
  State<PhotoGuideSheet> createState() => _PhotoGuideSheetState();
}

class _PhotoGuideSheetState extends State<PhotoGuideSheet> {
  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height;
    return SizedBox(
      height: (height * 0.72).clamp(420.0, 620.0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cómo fotografiar tus prendas',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() => _page = page),
                children: [for (final page in _pages) _GuidePageView(page)],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              label: 'Paso ${_page + 1} de ${_pages.length}',
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (!_isLast)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Saltar'),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: _next,
                  child: Text(_isLast ? 'Entendido' : 'Siguiente'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GuidePageView extends StatelessWidget {
  const _GuidePageView(this.page);

  final _GuidePage page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        Center(child: AnnieIconBubble(icon: page.icon, size: 72, iconSize: 36)),
        const SizedBox(height: AppSpacing.md),
        Text(
          page.title,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          page.intro,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final tip in page.tips)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(tip, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
