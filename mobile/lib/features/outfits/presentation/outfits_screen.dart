import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../wardrobe/domain/garment.dart';
import '../domain/outfit.dart';

class OutfitsScreen extends ConsumerStatefulWidget {
  const OutfitsScreen({super.key});

  @override
  ConsumerState<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends ConsumerState<OutfitsScreen> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    final outfits = ref.watch(outfitsProvider);
    final garments = ref.watch(garmentsProvider);
    if (outfits.isLoading || garments.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (outfits.hasError || garments.hasError) {
      return AnnieEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'No pudimos cargar tus outfits',
        message: 'Inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () {
          ref.invalidate(outfitsProvider);
          ref.invalidate(garmentsProvider);
        },
      );
    }
    final all = outfits.requireValue;
    final wardrobe = garments.requireValue;
    final filtered = all.where(_matchesTab).toList();
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnniePageHeader(
                      eyebrow:
                          '${all.length} ${all.length == 1 ? 'combinación' : 'combinaciones'}',
                      title: 'Outfits',
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'all', label: Text('Todos')),
                          ButtonSegment(
                            value: 'recommended',
                            label: Text('Sugeridos'),
                          ),
                          ButtonSegment(value: 'mine', label: Text('Míos')),
                          ButtonSegment(
                            value: 'favorites',
                            label: Text('Favoritos'),
                          ),
                        ],
                        selected: {_tab},
                        onSelectionChanged: (value) =>
                            setState(() => _tab = value.first),
                        showSelectedIcon: false,
                      ),
                    ),
                    if (_tab == 'recommended') ...[
                      const SizedBox(height: AppSpacing.md),
                      const AnnieDemoBadge(
                        label: 'Sugerencias ficticias de demostración',
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: AnnieEmptyState(
                  icon: _tab == 'favorites'
                      ? Icons.favorite_border
                      : Icons.auto_awesome_outlined,
                  title: switch (_tab) {
                    'recommended' => 'Sin sugerencias',
                    'mine' => 'No has creado outfits',
                    'favorites' => 'Sin favoritos',
                    _ => 'Aún no hay outfits',
                  },
                  message: switch (_tab) {
                    'recommended' =>
                      'Cuando tengas más prendas, ANNIE te propondrá combinaciones.',
                    'mine' =>
                      'Elige prendas de tu armario y guarda tu propia combinación.',
                    'favorites' =>
                      'Toca el corazón de un outfit para guardarlo aquí.',
                    _ => 'Combina prendas de tu armario para crear el primero.',
                  },
                  actionLabel: 'Crear outfit',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.outfitBuilder),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xxxl + 64,
                ),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.crossAxisExtent;
                    final columns = width >= 1024 ? 4 : width >= 600 ? 3 : 2;
                    return SliverGrid.builder(
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: AppSpacing.xl,
                        crossAxisSpacing: AppSpacing.regular,
                        childAspectRatio: 0.78,
                      ),
                      itemBuilder: (context, index) {
                        final outfit = filtered[index];
                        return OutfitCard(
                          outfit: outfit,
                          garments: outfit.garmentIds
                              .map((id) {
                                for (final garment in wardrobe) {
                                  if (garment.id == id) return garment;
                                }
                                return null;
                              })
                              .whereType<Garment>()
                              .toList(),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.outfitDetail,
                            arguments: outfit.id,
                          ),
                          onFavorite: () => ref
                              .read(outfitsProvider.notifier)
                              .toggleFavorite(outfit),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
        Positioned(
          right: AppSpacing.md,
          bottom: AppSpacing.md,
          child: FloatingActionButton.extended(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.outfitBuilder),
            icon: const Icon(Icons.add),
            label: const Text('Crear outfit'),
          ),
        ),
      ],
    );
  }

  bool _matchesTab(Outfit outfit) => switch (_tab) {
    'recommended' => outfit.origin == OutfitOrigin.recommended,
    'mine' => outfit.origin == OutfitOrigin.user,
    'favorites' => outfit.favorite,
    _ => true,
  };
}
