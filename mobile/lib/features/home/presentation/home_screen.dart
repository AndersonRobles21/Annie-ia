import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/state/navigation_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../outfits/domain/outfit.dart';
import '../../profile/domain/annie_profile.dart';
import '../../wardrobe/domain/garment.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _weather;
  String? _mood;
  int _ideaIndex = 0;

  @override
  Widget build(BuildContext context) {
    final garments = ref.watch(garmentsProvider);
    final outfits = ref.watch(outfitsProvider);
    final profile = ref.watch(profileProvider);
    if (garments.isLoading || outfits.isLoading || profile.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (garments.hasError || outfits.hasError || profile.hasError) {
      return _LoadError(
        onRetry: () {
          ref.invalidate(garmentsProvider);
          ref.invalidate(outfitsProvider);
          ref.invalidate(profileProvider);
        },
      );
    }
    return _homeContent(
      context,
      garments.requireValue,
      outfits.requireValue,
      profile.requireValue,
    );
  }

  Widget _homeContent(
    BuildContext context,
    List<Garment> garments,
    List<Outfit> outfits,
    AnnieProfile profile,
  ) {
    final firstName = profile.name.trim().split(RegExp(r'\s+')).first;
    final greeting = switch (DateTime.now().hour) {
      < 12 => 'Buenos días',
      < 19 => 'Buenas tardes',
      _ => 'Buenas noches',
    };
    final headerDate = _longDate(DateTime.now());
    final initials = profile.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final firstColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _dayContext(context),
            const SizedBox(height: AppSpacing.md),
            _todayCard(context, outfits, garments),
          ],
        );
        final secondColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _quickActions(context),
            const SizedBox(height: AppSpacing.md),
            _summary(context, garments, outfits),
          ],
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnniePageHeader(
                      eyebrow: headerDate,
                      title: '$greeting, $firstName',
                      trailing: Semantics(
                        label: 'Ir a tu perfil',
                        button: true,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => ref
                              .read(selectedTabProvider.notifier)
                              .select(3),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            child: Text(
                              initials,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: firstColumn),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(flex: 4, child: secondColumn),
                        ],
                      )
                    else ...[
                      firstColumn,
                      const SizedBox(height: AppSpacing.md),
                      secondColumn,
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    _recentGarments(context, garments),
                    if (outfits.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxl),
                      _moreOutfits(context, outfits, garments),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    const AnnieNotice(
                      icon: Icons.lightbulb_outline,
                      message:
                          'Para una buena foto, usa luz natural y un fondo liso; extiende la prenda completa dentro del encuadre.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dayContext(BuildContext context) {
    const weatherItems = [
      ('hot', 'Calor', Icons.wb_sunny_outlined),
      ('mild', 'Templado', Icons.cloud_outlined),
      ('rain', 'Lluvia', Icons.water_drop_outlined),
      ('cold', 'Frío', Icons.ac_unit),
    ];
    const moodItems = [
      ('calm', 'Calma'),
      ('energy', 'Energía'),
      ('confident', 'Confianza'),
      ('creative', 'Creatividad'),
      ('comfy', 'Comodidad'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '¿Cómo es tu día?',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            if (_weather != null || _mood != null)
              TextButton(
                onPressed: () => setState(() {
                  _weather = null;
                  _mood = null;
                  _ideaIndex = 0;
                }),
                child: const Text('Borrar'),
              ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (id, label, icon) in weatherItems)
              AnnieChoiceChip(
                label: label,
                selected: _weather == id,
                leading: Icon(icon, size: 18),
                onSelected: (selected) => setState(() {
                  _weather = selected ? id : null;
                  _ideaIndex = 0;
                }),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (id, label) in moodItems)
              AnnieChoiceChip(
                label: label,
                selected: _mood == id,
                onSelected: (selected) => setState(() {
                  _mood = selected ? id : null;
                  _ideaIndex = 0;
                }),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Eliges tú el clima: ANNIE todavía no consulta el pronóstico.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _todayCard(
    BuildContext context,
    List<Outfit> outfits,
    List<Garment> garments,
  ) {
    final suggestions = outfits
        .where((outfit) => outfit.origin == OutfitOrigin.recommended)
        .toList();
    if (suggestions.isEmpty) {
      return Card(
        child: AnnieEmptyState(
          icon: Icons.auto_awesome_outlined,
          title: 'Aún no hay sugerencias',
          message: 'Agrega prendas para descubrir ideas de combinación.',
          actionLabel: 'Agregar prenda',
          onAction: () =>
              Navigator.of(context).pushNamed(AppRoutes.addGarment),
        ),
      );
    }
    final outfit = suggestions[_ideaIndex % suggestions.length];
    final items = _garmentsFor(outfit, garments);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.hero.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'PARA HOY',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const Spacer(),
              const AnnieDemoBadge(label: 'Sugerencia demo'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 360;
              final media = SizedBox(
                width: compact ? double.infinity : 124,
                height: compact ? 200 : 212,
                child: OutfitCollage(
                  garments: items,
                  aspectRatio: compact ? 1.4 : 124 / 212,
                ),
              );
              final description = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(outfit.name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${outfit.occasion.label} · ${items.length} prendas',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_weather != null || _mood != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Elegido para: ${_contextLabel()}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const Spacer(),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton(
                        onPressed: () => Navigator.of(context).pushNamed(
                          AppRoutes.outfitDetail,
                          arguments: outfit.id,
                        ),
                        child: const Text('Ver outfit'),
                      ),
                      OutlinedButton.icon(
                        onPressed: suggestions.length < 2
                            ? null
                            : () => setState(() => _ideaIndex++),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Otra idea'),
                      ),
                    ],
                  ),
                ],
              );
              return compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        media,
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(height: 190, child: description),
                      ],
                    )
                  : SizedBox(
                      height: 212,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          media,
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: description),
                        ],
                      ),
                    );
            },
          ),
        ],
      ),
    );
  }

  Widget _quickActions(BuildContext context) {
    final items = [
      (
        icon: Icons.camera_alt_outlined,
        label: 'Agregar\nprenda',
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.addGarment),
      ),
      (
        icon: Icons.auto_awesome_outlined,
        label: 'Crear\noutfit',
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.outfitBuilder),
      ),
      (
        icon: Icons.accessibility_new,
        label: 'Avatar\n3D',
        onTap: () => _showAvatarStatus(context),
      ),
      (
        icon: Icons.favorite_border,
        label: 'Ver\nfavoritos',
        onTap: () {
          ref.read(wardrobeFavoritesOnlyProvider.notifier).set(true);
          ref.read(selectedTabProvider.notifier).select(1);
        },
      ),
    ];
    return Row(
      children: [
        for (final item in items)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Material(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  onTap: item.onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: AppSpacing.regular,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          item.label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _summary(
    BuildContext context,
    List<Garment> garments,
    List<Outfit> outfits,
  ) {
    final favoriteCount =
        garments.where((garment) => garment.favorite).length +
        outfits.where((outfit) => outfit.favorite).length;
    final categoryCounts = {
      for (final category in GarmentCategory.values)
        category: garments.where((g) => g.category == category).length,
    }..removeWhere((_, count) => count == 0);
    final palette = Theme.of(context).extension<AnnieColors>()!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.hero,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: palette.hero.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tu armario',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: palette.onHero,
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(selectedTabProvider.notifier).select(1),
                style: TextButton.styleFrom(foregroundColor: palette.onHero),
                child: const Text('Ver todo ›'),
              ),
            ],
          ),
          Row(
            children: [
              _summaryStat(context, garments.length, 'prendas', palette.onHero),
              _summaryStat(context, outfits.length, 'outfits', palette.onHero),
              _summaryStat(context, favoriteCount, 'favoritos', palette.onHero),
            ],
          ),
          if (categoryCounts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    for (final entry in categoryCounts.entries)
                      Expanded(
                        flex: entry.value,
                        child: ColoredBox(
                          color: palette.category(entry.key),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                for (final entry in categoryCounts.entries)
                  InkWell(
                    onTap: () {
                      ref
                          .read(wardrobeFavoritesOnlyProvider.notifier)
                          .set(false);
                      ref
                          .read(selectedTabProvider.notifier)
                          .select(1);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.category(entry.key),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${entry.key.shortLabel} ${entry.value}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: palette.onHero,
                                letterSpacing: 0,
                              ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryStat(
    BuildContext context,
    int value,
    String label,
    Color textColor,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: textColor,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: textColor.withValues(alpha: 0.82),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentGarments(BuildContext context, List<Garment> garments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnnieSectionHeader(
          title: 'Agregadas recientemente',
          actionLabel: 'Ver armario',
          onAction: () => ref.read(selectedTabProvider.notifier).select(1),
        ),
        if (garments.isEmpty)
          AnnieEmptyState(
            icon: Icons.checkroom_outlined,
            title: 'Aún no hay prendas',
            message: 'Agrega tu primera prenda con una foto.',
            actionLabel: 'Agregar prenda',
            onAction: () =>
                Navigator.of(context).pushNamed(AppRoutes.addGarment),
          )
        else
          SizedBox(
            height: 238,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: garments.length > 8 ? 8 : garments.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppSpacing.regular),
              itemBuilder: (context, index) => SizedBox(
                width: 144,
                child: GarmentCard(
                  garment: garments.reversed.toList()[index],
                  onTap: () => _openGarment(
                    context,
                    garments.reversed.toList()[index],
                  ),
                  onFavorite: () => ref
                      .read(garmentsProvider.notifier)
                      .toggleFavorite(garments.reversed.toList()[index]),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _moreOutfits(
    BuildContext context,
    List<Outfit> outfits,
    List<Garment> garments,
  ) {
    final suggestions = outfits
        .where((outfit) => outfit.origin == OutfitOrigin.recommended)
        .skip(1)
        .toList();
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnnieSectionHeader(
          title: 'Más ideas para ti',
          actionLabel: 'Ver todas',
          onAction: () => ref.read(selectedTabProvider.notifier).select(2),
        ),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: suggestions.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppSpacing.regular),
            itemBuilder: (context, index) {
              final outfit = suggestions[index];
              return SizedBox(
                width: 220,
                child: OutfitCard(
                  outfit: outfit,
                  garments: _garmentsFor(outfit, garments),
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.outfitDetail,
                    arguments: outfit.id,
                  ),
                  onFavorite: () => ref
                      .read(outfitsProvider.notifier)
                      .toggleFavorite(outfit),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Garment> _garmentsFor(Outfit outfit, List<Garment> garments) {
    return outfit.garmentIds
        .map((id) {
          for (final garment in garments) {
            if (garment.id == id) return garment;
          }
          return null;
        })
        .whereType<Garment>()
        .toList();
  }

  String _contextLabel() {
    final weather = {
      'hot': 'Calor',
      'mild': 'Templado',
      'rain': 'Lluvia',
      'cold': 'Frío',
    }[_weather];
    final mood = {
      'calm': 'Calma',
      'energy': 'Energía',
      'confident': 'Confianza',
      'creative': 'Creatividad',
      'comfy': 'Comodidad',
    }[_mood];
    return [weather, mood].whereType<String>().join(' · ');
  }

  void _openGarment(BuildContext context, Garment garment) {
    Navigator.of(context).pushNamed(
      AppRoutes.garmentDetail,
      arguments: garment.id,
    );
  }

  void _showAvatarStatus(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Avatar 3D'),
            SizedBox(height: AppSpacing.sm),
            Text(
              'El módulo 3D se incorporará en una fase posterior. Aquí no se simulan tallas, medidas ni ajuste físico.',
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AnnieEmptyState(
    icon: Icons.cloud_off_outlined,
    title: 'No pudimos cargar tu armario',
    message: 'Inténtalo de nuevo. Tus datos locales no se han modificado.',
    actionLabel: 'Reintentar',
    onAction: onRetry,
  );
}

String _longDate(DateTime date) {
  const weekdays = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];
  const months = [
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
  return '${weekdays[date.weekday - 1]}, ${date.day} de ${months[date.month - 1]}';
}
