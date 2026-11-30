import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../outfits/domain/outfit.dart';
import '../domain/garment.dart';

class GarmentDetailScreen extends ConsumerWidget {
  const GarmentDetailScreen({super.key, required this.garmentId});

  final String garmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garments = ref.watch(garmentsProvider);
    final outfits = ref.watch(outfitsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prenda'),
        actions: [
          if (garments.value case final items?)
            for (final garment in items.where((g) => g.id == garmentId))
              IconButton(
                tooltip: garment.favorite
                    ? 'Quitar de favoritos'
                    : 'Agregar a favoritos',
                onPressed: () =>
                    ref.read(garmentsProvider.notifier).toggleFavorite(garment),
                icon: Icon(
                  garment.favorite ? Icons.favorite : Icons.favorite_border,
                  color: garment.favorite
                      ? Theme.of(context).extension<AnnieColors>()!.favorite
                      : null,
                ),
              ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: garments.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => AnnieEmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'No pudimos cargar la prenda',
            message: 'Vuelve al armario e inténtalo de nuevo.',
            actionLabel: 'Volver al armario',
            onAction: () => Navigator.of(context).pop(),
          ),
          data: (items) {
            Garment? garment;
            for (final item in items) {
              if (item.id == garmentId) garment = item;
            }
            if (garment == null) {
              return const AnnieEmptyState(
                icon: Icons.checkroom_outlined,
                title: 'Prenda no encontrada',
                message: 'Puede que ya no esté en tu armario.',
              );
            }
            final item = garment;
            final relatedOutfits = outfits.value
                    ?.where(
                      (outfit) => outfit.garmentIds.contains(item.id),
                    )
                    .toList() ??
                const <Outfit>[];
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final media = ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: GarmentMedia(garment: item, square: true),
                );
                final details = _garmentDetails(
                  context,
                  item,
                  relatedOutfits,
                );
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.xxl,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: media),
                                const SizedBox(width: AppSpacing.xxxl),
                                Expanded(child: details),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                media,
                                const SizedBox(height: AppSpacing.xl),
                                details,
                              ],
                            ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _garmentDetails(
    BuildContext context,
    Garment garment,
    List<Outfit> relatedOutfits,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _Tag(
              label: garment.category.label,
              color: Theme.of(context)
                  .extension<AnnieColors>()!
                  .category(garment.category),
            ),
            _Tag(label: garment.type.label),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(garment.name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Agregada el ${_formatLongDate(garment.createdAt)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Attribute(
                  title: 'Colores',
                  child: Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: garment.colors
                        .map((color) => _ColorLabel(color: color))
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Attribute(
                  title: 'Temporadas',
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: garment.seasons
                        .map((season) => _Tag(label: season.label))
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Attribute(
                  title: 'Ocasiones',
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: garment.occasions
                        .map((occasion) => _Tag(label: occasion.label))
                        .toList(),
                  ),
                ),
                if (garment.notes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  _Attribute(
                    title: 'Notas',
                    child: Text(garment.notes),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(
            AppRoutes.outfitBuilder,
            arguments: garment.id,
          ),
          icon: const Icon(Icons.auto_awesome_outlined),
          label: const Text('Crear outfit con esta prenda'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (context) => const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              child: AnnieNotice(
                message:
                    'El módulo de avatar 3D está previsto para una fase futura. No se representa aquí una simulación de ajuste.',
              ),
            ),
          ),
          icon: const Icon(Icons.accessibility_new),
          label: const Text('Ver en el avatar 3D'),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('En tus outfits', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (relatedOutfits.isEmpty)
          Text(
            'Todavía no forma parte de ningún outfit.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final outfit in relatedOutfits)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                child: Icon(Icons.auto_awesome_outlined),
              ),
              title: Text(outfit.name),
              subtitle: Text(
                '${outfit.occasion.label} · ${outfit.garmentIds.length} prendas',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.outfitDetail,
                arguments: outfit.id,
              ),
            ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tagColor = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: tagColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: tagColor,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _Attribute extends StatelessWidget {
  const _Attribute({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      child,
    ],
  );
}

class _ColorLabel extends StatelessWidget {
  const _ColorLabel({required this.color});

  final GarmentColor color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: color.value,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black12),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text(color.label, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

String _formatLongDate(DateTime date) =>
    '${date.day} de ${_monthNames[date.month - 1]} de ${date.year}';

const _monthNames = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];
