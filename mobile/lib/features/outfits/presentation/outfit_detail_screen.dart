import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../wardrobe/domain/garment.dart';
import '../domain/outfit.dart';

class OutfitDetailScreen extends ConsumerWidget {
  const OutfitDetailScreen({super.key, required this.outfitId});

  final String outfitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outfits = ref.watch(outfitsProvider);
    final garments = ref.watch(garmentsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Outfit')),
      body: outfits.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => const AnnieEmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'No pudimos cargar el outfit',
          message: 'Vuelve a la lista e inténtalo de nuevo.',
        ),
        data: (items) {
          Outfit? outfit;
          for (final item in items) {
            if (item.id == outfitId) outfit = item;
          }
          if (outfit == null) {
            return const AnnieEmptyState(
              icon: Icons.auto_awesome_outlined,
              title: 'Outfit no encontrado',
              message: 'Puede que ya no esté disponible.',
            );
          }
          final item = outfit;
          final pieces = (garments.value ?? const <Garment>[])
              .where((garment) => item.garmentIds.contains(garment.id))
              .toList();
          final palette = Theme.of(context).extension<AnnieColors>()!;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xxl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (item.origin == OutfitOrigin.recommended)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: AnnieDemoBadge(
                          label: 'Sugerido de demostración',
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    OutfitCollage(garments: pieces, aspectRatio: 1),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${item.occasion.label} · ${pieces.length} prendas',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '¿Qué te parece?',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: item.favorite
                              ? 'Quitar de favoritos'
                              : 'Agregar a favoritos',
                          onPressed: () => ref
                              .read(outfitsProvider.notifier)
                              .toggleFavorite(item),
                          icon: Icon(
                            item.favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: item.favorite ? palette.favorite : null,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        for (var rating = 1; rating <= 5; rating++)
                          IconButton(
                            tooltip: '$rating de 5 estrellas',
                            onPressed: () => ref
                                .read(outfitsProvider.notifier)
                                .rate(item, rating),
                            icon: Icon(
                              rating <= item.rating
                                  ? Icons.star
                                  : Icons.star_border,
                              color: palette.rating,
                            ),
                          ),
                      ],
                    ),
                    Text(
                      item.rating == 0
                          ? 'Toca una estrella para calificar.'
                          : 'Tu calificación ajustará futuras sugerencias (demostración).',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '¿Por qué funciona?',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                                const AnnieDemoBadge(
                                  label: 'Reglas demo',
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const Text(
                              'La combinación se muestra como demostración local. No usa inteligencia artificial ni aprende de tus valoraciones.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text('Prendas', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    for (final garment in pieces)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SizedBox(
                          width: 56,
                          height: 56,
                          child: GarmentMedia(
                            garment: garment,
                            square: true,
                          ),
                        ),
                        title: Text(garment.name),
                        subtitle: Text(garment.category.label),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.garmentDetail,
                          arguments: garment.id,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
