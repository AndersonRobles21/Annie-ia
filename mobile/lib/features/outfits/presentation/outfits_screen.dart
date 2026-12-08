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
                      trailing: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.history),
                        icon: const Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                        ),
                        label: const Text('Historial'),
                      ),
                    ),
                    _OutfitsSummary(
                      total: all.length,
                      favorites: all.where((o) => o.favorite).length,
                      suggested: all
                          .where((o) => o.origin == OutfitOrigin.recommended)
                          .length,
                      onCreate: () =>
                          Navigator.of(context)
                              .pushNamed(AppRoutes.outfitBuilder),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AnniePillTabs<String>(
                      selected: _tab,
                      onSelected: (value) => setState(() => _tab = value),
                      tabs: [
                        (
                          value: 'all',
                          label: 'Todos',
                          icon: Icons.grid_view_rounded,
                          count: all.length,
                        ),
                        (
                          value: 'recommended',
                          label: 'Sugeridos',
                          icon: Icons.auto_awesome,
                          count: all
                              .where(
                                (o) => o.origin == OutfitOrigin.recommended,
                              )
                              .length,
                        ),
                        (
                          value: 'mine',
                          label: 'Míos',
                          icon: Icons.brush_outlined,
                          count: all
                              .where((o) => o.origin == OutfitOrigin.user)
                              .length,
                        ),
                        (
                          value: 'favorites',
                          label: 'Favoritos',
                          icon: Icons.favorite_rounded,
                          count: all.where((o) => o.favorite).length,
                        ),
                      ],
                    ),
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
                    'recommended' => 'Cuando tengas más prendas, ANNIE te propondrá combinaciones.',
                    'mine' => 'Elige prendas de tu armario y guarda tu propia combinación.',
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
                    final columns = width >= 1024
                        ? 4
                        : width >= 600
                        ? 3
                        : 2;
                    return SliverGrid.builder(
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 0.72,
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
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppGradients.heroFor(context),
              borderRadius: BorderRadius.circular(999),
              boxShadow: AppShadows.glow(AppColors.rose),
            ),
            child: FloatingActionButton.extended(
              heroTag: 'create-outfit',
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              highlightElevation: 0,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.outfitBuilder),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Crear outfit'),
            ),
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

/// Banner con el degradado de marca: resumen de la colección de outfits.
class _OutfitsSummary extends StatelessWidget {
  const _OutfitsSummary({
    required this.total,
    required this.favorites,
    required this.suggested,
    required this.onCreate,
  });

  final int total;
  final int favorites;
  final int suggested;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = total == 0
        ? 'Combina tus prendas y crea tu primer look.'
        : favorites == 0
        ? '¿Cuál te encanta? Marca tus favoritos con el corazón.'
        : '¡Tienes $favorites ${favorites == 1 ? 'look favorito' : 'looks favoritos'}!';
    return AnnieGradientBanner(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.style_rounded, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.regular),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tu estilo',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _SummaryStat(
                value: total,
                label: 'Outfits',
                icon: Icons.checkroom_rounded,
              ),
              const SizedBox(width: AppSpacing.sm),
              _SummaryStat(
                value: favorites,
                label: 'Favoritos',
                icon: Icons.favorite_rounded,
              ),
              const SizedBox(width: AppSpacing.sm),
              _SummaryStat(
                value: suggested,
                label: 'De ANNIE',
                icon: Icons.auto_awesome,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.value,
    required this.label,
    required this.icon,
  });

  final int value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.regular,
          vertical: AppSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  '$value',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
