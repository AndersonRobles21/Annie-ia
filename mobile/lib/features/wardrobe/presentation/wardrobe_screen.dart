import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/state/navigation_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../domain/garment.dart';

class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});

  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  GarmentCategory? _category;
  final Set<GarmentColor> _colors = {};
  final Set<Season> _seasons = {};
  bool _favoritesOnly = false;
  bool _sortByName = false;

  @override
  void initState() {
    super.initState();
    _favoritesOnly = ref.read(wardrobeFavoritesOnlyProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(wardrobeFavoritesOnlyProvider, (previous, next) {
      if (next != _favoritesOnly && mounted) {
        setState(() {
          _favoritesOnly = next;
          if (next) _category = null;
        });
      }
    });
    final garments = ref.watch(garmentsProvider);
    if (garments.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (garments.hasError) {
      return AnnieEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'No pudimos cargar el armario',
        message: 'Revisa e inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => ref.invalidate(garmentsProvider),
      );
    }
    final all = garments.requireValue;
    final filtered = _filter(all);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = switch (constraints.maxWidth) {
          >= 1280 => 5,
          >= 900 => 4,
          >= 600 => 3,
          _ => 2,
        };
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnniePageHeader(
                      eyebrow:
                          '${all.length} ${all.length == 1 ? 'prenda guardada' : 'prendas guardadas'}',
                      title: 'Armario',
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => setState(() {
                              _query = value.trim();
                            }),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Buscar prenda o color',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Borrar búsqueda',
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                      icon: const Icon(Icons.close),
                                    ),
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(999),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        OutlinedButton.icon(
                          // El tema usa Size.fromHeight(48) (ancho mínimo
                          // infinito); dentro de un Row el botón debe
                          // ajustarse a su contenido.
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: () => _openFilters(all),
                          icon: const Icon(Icons.tune, size: 18),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Filtros'),
                              if (_activeFilterCount > 0) ...[
                                const SizedBox(width: AppSpacing.sm),
                                _countBadge(context, _activeFilterCount),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          AnnieChoiceChip(
                            label: 'Todas',
                            selected: _category == null && !_favoritesOnly,
                            onSelected: (_) => setState(() {
                              _category = null;
                              _favoritesOnly = false;
                              ref
                                  .read(wardrobeFavoritesOnlyProvider.notifier)
                                  .set(false);
                            }),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          AnnieChoiceChip(
                            label: 'Favoritas',
                            selected: _favoritesOnly,
                            leading: const Icon(
                              Icons.favorite_border,
                              size: 16,
                            ),
                            onSelected: (selected) => setState(() {
                              _favoritesOnly = selected;
                              _category = null;
                              ref
                                  .read(wardrobeFavoritesOnlyProvider.notifier)
                                  .set(selected);
                            }),
                          ),
                          for (final category in GarmentCategory.values) ...[
                            const SizedBox(width: AppSpacing.sm),
                            AnnieChoiceChip(
                              label: category.shortLabel,
                              count: all
                                  .where((g) => g.category == category)
                                  .length,
                              selected: _category == category,
                              onSelected: (_) => setState(() {
                                _category = _category == category
                                    ? null
                                    : category;
                                _favoritesOnly = false;
                                ref
                                    .read(
                                      wardrobeFavoritesOnlyProvider.notifier,
                                    )
                                    .set(false);
                              }),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_activeTokens.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final token in _activeTokens)
                            InputChip(
                              label: Text(token.label),
                              avatar: token.color == null
                                  ? null
                                  : CircleAvatar(
                                      backgroundColor: token.color,
                                      radius: 7,
                                    ),
                              onDeleted: () => setState(token.remove),
                              deleteIcon: const Icon(Icons.close, size: 16),
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary,
                              labelStyle: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              '${filtered.length} ${filtered.length == 1 ? 'prenda' : 'prendas'}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ),
                        if (_hasFilters)
                          TextButton(
                            onPressed: _clearFilters,
                            child: const Text('Limpiar filtros'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (all.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: AnnieEmptyState(
                  icon: Icons.checkroom_outlined,
                  title: 'Tu armario está vacío',
                  message: 'Fotografía tu primera prenda y ANNIE te ayudará a organizarla.',
                  actionLabel: 'Agregar prenda',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.addGarment),
                ),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: AnnieEmptyState(
                  icon: Icons.search,
                  title: 'Sin resultados',
                  message: 'Ninguna prenda coincide con la búsqueda o los filtros seleccionados.',
                  actionLabel: 'Limpiar filtros',
                  onAction: _clearFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xxl,
                ),
                sliver: SliverGrid.builder(
                  itemCount: filtered.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: AppSpacing.regular,
                    mainAxisSpacing: AppSpacing.lg,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final garment = filtered[index];
                    return GarmentCard(
                      garment: garment,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.garmentDetail,
                        arguments: garment.id,
                      ),
                      onFavorite: () => ref
                          .read(garmentsProvider.notifier)
                          .toggleFavorite(garment),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  List<Garment> _filter(List<Garment> garments) {
    return _filterWith(
      garments,
      colors: _colors,
      seasons: _seasons,
      sortByName: _sortByName,
    );
  }

  List<Garment> _filterWith(
    List<Garment> garments, {
    required Set<GarmentColor> colors,
    required Set<Season> seasons,
    required bool sortByName,
  }) {
    final queryTerms = _fold(_query)
        .split(RegExp(r'\s+'))
        .where((x) => x.isNotEmpty);
    final filtered = garments.where((garment) {
      if (_category != null && garment.category != _category) return false;
      if (_favoritesOnly && !garment.favorite) return false;
      if (colors.isNotEmpty &&
          !garment.colors.any((color) => colors.contains(color))) {
        return false;
      }
      if (seasons.isNotEmpty &&
          !garment.seasons.any((season) => seasons.contains(season))) {
        return false;
      }
      final searchable = _fold(
        [
          garment.name,
          garment.notes,
          garment.category.label,
          garment.type.label,
          ...garment.colors.map((color) => color.label),
          ...garment.seasons.map((season) => season.label),
        ].join(' '),
      );
      return queryTerms.every(searchable.contains);
    }).toList();
    if (sortByName) {
      filtered.sort((a, b) => a.name.compareTo(b.name));
    } else {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return filtered;
  }

  String _fold(String value) => value
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n');

  bool get _hasFilters =>
      _query.isNotEmpty ||
      _category != null ||
      _favoritesOnly ||
      _colors.isNotEmpty ||
      _seasons.isNotEmpty ||
      _sortByName;

  int get _activeFilterCount =>
      _colors.length + _seasons.length + (_sortByName ? 1 : 0);

  List<_ActiveToken> get _activeTokens => [
    for (final color in _colors)
      _ActiveToken(
        label: color.label,
        color: color.value,
        remove: () => _colors.remove(color),
      ),
    for (final season in _seasons)
      _ActiveToken(label: season.label, remove: () => _seasons.remove(season)),
    if (_sortByName)
      _ActiveToken(label: 'Nombre A–Z', remove: () => _sortByName = false),
  ];

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = null;
      _favoritesOnly = false;
      _colors.clear();
      _seasons.clear();
      _sortByName = false;
    });
    ref.read(wardrobeFavoritesOnlyProvider.notifier).set(false);
  }

  Future<void> _openFilters(List<Garment> garments) async {
    final draftColors = Set<GarmentColor>.of(_colors);
    final draftSeasons = Set<Season>.of(_seasons);
    var draftSortByName = _sortByName;
    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final count = _filterWith(
            garments,
            colors: draftColors,
            seasons: draftSeasons,
            sortByName: draftSortByName,
          ).length;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Filtros',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Color', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.regular,
                    runSpacing: AppSpacing.regular,
                    children: [
                      for (final color in GarmentColor.values)
                        _ColorFilterSwatch(
                          color: color,
                          selected: draftColors.contains(color),
                          onTap: () => setSheetState(() {
                            if (!draftColors.add(color)) {
                              draftColors.remove(color);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Temporada',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final season in Season.values)
                        AnnieChoiceChip(
                          label: season.label,
                          selected: draftSeasons.contains(season),
                          onSelected: (_) => setSheetState(() {
                            if (!draftSeasons.add(season)) {
                              draftSeasons.remove(season);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Ordenar',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Más recientes')),
                      ButtonSegment(value: true, label: Text('Nombre A–Z')),
                    ],
                    selected: {draftSortByName},
                    onSelectionChanged: (value) =>
                        setSheetState(() => draftSortByName = value.first),
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              draftColors.clear();
                              draftSeasons.clear();
                              draftSortByName = false;
                            });
                          },
                          child: const Text('Limpiar'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(
                            'Ver $count ${count == 1 ? 'prenda' : 'prendas'}',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (apply == true && mounted) {
      setState(() {
        _colors
          ..clear()
          ..addAll(draftColors);
        _seasons
          ..clear()
          ..addAll(draftSeasons);
        _sortByName = draftSortByName;
      });
    }
  }

  Widget _countBadge(BuildContext context, int count) {
    return Container(
      height: 20,
      constraints: const BoxConstraints(minWidth: 20),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onPrimary,
          fontSize: 11,
          height: 1,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _ActiveToken {
  const _ActiveToken({required this.label, required this.remove, this.color});

  final String label;
  final Color? color;
  final VoidCallback remove;
}

class _ColorFilterSwatch extends StatelessWidget {
  const _ColorFilterSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final GarmentColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: color.label,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.value,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? primary : Colors.black.withValues(alpha: 0.14),
              width: selected ? 3 : 1,
            ),
          ),
          child: selected
              ? Icon(
                  Icons.check,
                  size: 18,
                  color: color.isLight ? AppColors.ink : Colors.white,
                )
              : null,
        ),
      ),
    );
  }
}
