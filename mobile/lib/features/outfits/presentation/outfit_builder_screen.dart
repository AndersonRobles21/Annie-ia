import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/data/ids.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../recommendations/domain/outfit_recommender.dart';
import '../../wardrobe/domain/garment.dart';
import '../../weather/weather_providers.dart';
import '../domain/outfit.dart';
import '../../../app/router.dart';

/// Crea un outfit o, con [outfitId], edita uno existente.
class OutfitBuilderScreen extends ConsumerStatefulWidget {
  const OutfitBuilderScreen({super.key, this.initialGarmentId, this.outfitId});

  final String? initialGarmentId;
  final String? outfitId;

  @override
  ConsumerState<OutfitBuilderScreen> createState() =>
      _OutfitBuilderScreenState();
}

class _OutfitBuilderScreenState extends ConsumerState<OutfitBuilderScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final Map<GarmentCategory, String> _slots = {};
  Occasion _occasion = Occasion.casual;
  String? _slotError;
  bool _saving = false;

  static const _optional = {
    GarmentCategory.dresses,
    GarmentCategory.outerwear,
    GarmentCategory.accessories,
  };

  /// Outfit que se está editando; `null` al crear.
  Outfit? _editing;

  @override
  void initState() {
    super.initState();
    final outfitId = widget.outfitId;
    if (outfitId != null) {
      final outfits = ref.read(outfitsProvider).value ?? const <Outfit>[];
      final garments = ref.read(garmentsProvider).value ?? const <Garment>[];
      for (final outfit in outfits.where((o) => o.id == outfitId)) {
        _editing = outfit;
        _nameController.text = outfit.name;
        _occasion = outfit.occasion;
        for (final garment in garments) {
          if (outfit.garmentIds.contains(garment.id)) {
            _slots.putIfAbsent(garment.category, () => garment.id);
          }
        }
      }
    }
    final id = widget.initialGarmentId;
    if (id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final garments = ref.read(garmentsProvider).value ?? const [];
        for (final garment in garments) {
          if (garment.id == id && mounted) {
            setState(() => _slots[garment.category] = garment.id);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final garments = ref.watch(garmentsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.outfitId == null ? 'Crear outfit' : 'Editar outfit'),
      ),
      body: garments.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => const AnnieEmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'No pudimos cargar las prendas',
          message: 'Vuelve a intentarlo desde tu armario.',
        ),
        data: (items) => Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xxxl,
                ),
                sliver: SliverList.list(
                  children: [
                    if (_selected(items).isNotEmpty) ...[
                      OutfitCollage(
                        garments: _selected(items),
                        aspectRatio: 1.8,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    const AnnieNotice(
                      message: 'ANNIE propone una combinación con tus prendas disponibles; puedes cambiar cada una.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => _fillSuggestion(items),
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: const Text('Generar recomendación'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Prendas',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (_slotError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          _slotError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    for (final category in GarmentCategory.values)
                      _slotTile(context, category, items),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _nameController,
                      maxLength: 40,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del outfit',
                        hintText: 'Ej. Reunión del lunes',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().length < 2) {
                          return 'Ponle un nombre de al menos 2 caracteres.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Ocasión',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final occasion in Occasion.values)
                          AnnieChoiceChip(
                            label: occasion.label,
                            selected: _occasion == occasion,
                            onSelected: (_) =>
                                setState(() => _occasion = occasion),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    FilledButton.icon(
                      onPressed: _saving ? null : () => _save(items),
                      icon: _saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(
                        _editing == null ? 'Guardar outfit' : 'Guardar cambios',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slotTile(
    BuildContext context,
    GarmentCategory category,
    List<Garment> garments,
  ) {
    final selectedId = _slots[category];
    Garment? selected;
    for (final garment in garments) {
      if (garment.id == selectedId) selected = garment;
    }
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: selected == null
            ? Icon(
                _categoryIcon(category),
                color: Theme.of(context).colorScheme.primary,
              )
            : SizedBox(
                width: 48,
                height: 48,
                child: GarmentMedia(garment: selected, square: true),
              ),
        title: Text(category.label),
        subtitle: Text(
          selected?.name ??
              (_optional.contains(category) ? 'Opcional' : 'Sin elegir'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: selected == null
            ? const Icon(Icons.add)
            : IconButton(
                tooltip: 'Quitar ${category.label.toLowerCase()}',
                onPressed: () => setState(() {
                  _slots.remove(category);
                  _slotError = null;
                }),
                icon: const Icon(Icons.close),
              ),
        onTap: () => _openPicker(category, garments),
      ),
    );
  }

  Future<void> _openPicker(
    GarmentCategory category,
    List<Garment> garments,
  ) async {
    final options = garments
        .where((garment) => garment.category == category)
        .toList();
    if (options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Agrega prendas de ${category.label.toLowerCase()} primero.',
          ),
        ),
      );
      return;
    }
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xxl,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                'Elegir ${category.label.toLowerCase()}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final garment in options)
              ListTile(
                leading: SizedBox(
                  width: 52,
                  height: 52,
                  child: GarmentMedia(garment: garment, square: true),
                ),
                title: Text(garment.name),
                subtitle: Text(garment.colors.first.label),
                trailing: _slots[category] == garment.id
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(garment.id),
              ),
          ],
        ),
      ),
    );
    if (id != null && mounted) {
      setState(() {
        if (category == GarmentCategory.dresses) {
          _slots.remove(GarmentCategory.tops);
          _slots.remove(GarmentCategory.bottoms);
        } else if (category == GarmentCategory.tops ||
            category == GarmentCategory.bottoms) {
          _slots.remove(GarmentCategory.dresses);
        }
        _slots[category] = id;
        _slotError = null;
      });
    }
  }

  /// Completa el outfit con la mejor combinación del recomendador que
  /// incluya las prendas ya elegidas (clima de hoy y lo aprendido de tus
  /// "me gusta / no me gusta").
  void _fillSuggestion(List<Garment> allGarments) {
    final best = OutfitRecommender(
      garments: allGarments,
      weather: ref.read(todayForecastProvider).value?.kind,
      feedback: ref.read(feedbackProvider).value ?? const [],
      outfits: ref.read(outfitsProvider).value ?? const [],
      wears: ref.read(wearsProvider).value ?? const [],
    ).recommend(limit: 1, required: _slots.values.toSet());
    if (best.isNotEmpty) {
      final byId = {for (final g in allGarments) g.id: g};
      final suggestion = best.first;
      setState(() {
        _slots
          ..clear()
          ..addAll({
            for (final id in suggestion.garmentIds)
              if (byId[id] case final g?) g.category: id,
          });
        _occasion = suggestion.occasion;
        if (_nameController.text.trim().isEmpty) {
          _nameController.text = suggestion.name;
        }
        _slotError = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Propuesta creada con tus prendas disponibles.'),
        ),
      );
      return;
    }
    _fillFirstAvailable(allGarments);
  }

  /// Respaldo cuando las prendas elegidas no permiten una combinación
  /// válida: completa cada hueco con la primera prenda disponible.
  void _fillFirstAvailable(List<Garment> allGarments) {
    // Solo se sugieren prendas disponibles (no en lavandería ni prestadas).
    final garments = allGarments.where((g) => g.isAvailable).toList();
    final suggestion = Map<GarmentCategory, String>.of(_slots);
    final hasDress = suggestion.containsKey(GarmentCategory.dresses);
    if (!hasDress) {
      for (final category in [GarmentCategory.tops, GarmentCategory.bottoms]) {
        if (suggestion.containsKey(category)) continue;
        final first = garments.where((g) => g.category == category);
        if (first.isNotEmpty) suggestion[category] = first.first.id;
      }
      if (!suggestion.containsKey(GarmentCategory.tops) ||
          !suggestion.containsKey(GarmentCategory.bottoms)) {
        final dress = garments.where(
          (g) => g.category == GarmentCategory.dresses,
        );
        if (dress.isNotEmpty) {
          suggestion
            ..remove(GarmentCategory.tops)
            ..remove(GarmentCategory.bottoms)
            ..putIfAbsent(GarmentCategory.dresses, () => dress.first.id);
        }
      }
    }
    if (!suggestion.containsKey(GarmentCategory.shoes)) {
      final shoes = garments.where((g) => g.category == GarmentCategory.shoes);
      if (shoes.isNotEmpty) suggestion[GarmentCategory.shoes] = shoes.first.id;
    }
    setState(() {
      _slots
        ..clear()
        ..addAll(suggestion);
      _slotError = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Propuesta creada con tus prendas disponibles.'),
      ),
    );
  }

  List<Garment> _selected(List<Garment> garments) => _slots.values
      .map((id) {
        for (final garment in garments) {
          if (garment.id == id) return garment;
        }
        return null;
      })
      .whereType<Garment>()
      .toList();

  Future<void> _save(List<Garment> garments) async {
    if (!_formKey.currentState!.validate()) return;
    final selected = _selected(garments);
    final hasDress = selected.any(
      (garment) => garment.category == GarmentCategory.dresses,
    );
    final hasTop = selected.any(
      (garment) => garment.category == GarmentCategory.tops,
    );
    final hasBottom = selected.any(
      (garment) => garment.category == GarmentCategory.bottoms,
    );
    if (selected.length < 2 || !(hasDress || (hasTop && hasBottom))) {
      setState(
        () => _slotError =
            'Elige al menos 2 prendas e incluye arriba y abajo, o un vestido.',
      );
      return;
    }
    setState(() => _saving = true);
    final garmentIds = selected.map((garment) => garment.id).toList();
    final editing = _editing;
    final outfit = editing != null
        ? editing.copyWith(
            name: _nameController.text.trim(),
            garmentIds: garmentIds,
            occasion: _occasion,
          )
        : Outfit(
            id: newId(),
            name: _nameController.text.trim(),
            garmentIds: garmentIds,
            occasion: _occasion,
            origin: OutfitOrigin.user,
            createdAt: DateTime.now(),
          );
    try {
      final saved = await ref.read(outfitsProvider.notifier).save(outfit);
      if (!mounted) return;
      if (editing != null) {
        Navigator.of(context).pop();
        return;
      }
      Navigator.of(context)
          .pushReplacementNamed(AppRoutes.outfitDetail, arguments: saved.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el outfit: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

IconData _categoryIcon(GarmentCategory category) => switch (category) {
  GarmentCategory.tops => Icons.checkroom_outlined,
  GarmentCategory.bottoms => Icons.straighten,
  GarmentCategory.dresses => Icons.dry_cleaning_outlined,
  GarmentCategory.outerwear => Icons.ac_unit,
  GarmentCategory.shoes => Icons.hiking_outlined,
  GarmentCategory.accessories => Icons.shopping_bag_outlined,
};
