import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../avatar/presentation/avatar_view.dart';
import '../../wardrobe/domain/garment.dart';
import '../domain/outfit.dart';
import '../domain/outfit_calendar.dart';

class OutfitDetailScreen extends ConsumerWidget {
  const OutfitDetailScreen({super.key, required this.outfitId});

  final String outfitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outfits = ref.watch(outfitsProvider);
    final garments = ref.watch(garmentsProvider);
    final wears = ref.watch(wearsProvider).value ?? const <OutfitWear>[];
    final plans = ref.watch(plansProvider).value ?? const <OutfitPlan>[];
    final today = CalendarDay.today();
    final tomorrow = today.addDays(1);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu look'),
        actions: [
          if (outfits.value case final items?)
            for (final outfit in items.where((o) => o.id == outfitId))
              PopupMenuButton<_OutfitAction>(
                tooltip: 'Más opciones',
                onSelected: (action) => switch (action) {
                  _OutfitAction.edit => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.editOutfit, arguments: outfit.id),
                  _OutfitAction.delete => _confirmDelete(context, ref, outfit),
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _OutfitAction.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Editar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _OutfitAction.delete,
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Eliminar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
        ],
      ),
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
                    _OutfitVisual(pieces: pieces),
                    const SizedBox(height: AppSpacing.lg),
                    _TitleCard(
                      outfit: item,
                      pieces: pieces,
                      onFavorite: () => ref
                          .read(outfitsProvider.notifier)
                          .toggleFavorite(item),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AnnieSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const AnnieSectionHeader(
                            title: '¿Te lo pones?',
                            icon: Icons.today_rounded,
                          ),
                          _DailyActions(
                            outfit: item,
                            wornToday: wears.any(
                              (w) => w.outfitId == item.id && w.day == today,
                            ),
                            plannedTomorrow: plans.any(
                              (p) => p.outfitId == item.id && p.day == tomorrow,
                            ),
                            otherPlanTomorrow: plans.any(
                              (p) => p.outfitId != item.id && p.day == tomorrow,
                            ),
                            wears: [
                              for (final w in wears)
                                if (w.outfitId == item.id) w,
                            ],
                            unavailable: [
                              for (final g in pieces)
                                if (!g.isAvailable) g,
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AnnieSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AnnieSectionHeader(
                            title: '¿Qué te parece?',
                            icon: Icons.star_rounded,
                          ),
                          Wrap(
                            spacing: AppSpacing.xs,
                            children: [
                              for (var rating = 1; rating <= 5; rating++)
                                IconButton(
                                  tooltip: '$rating de 5 estrellas',
                                  iconSize: 34,
                                  onPressed: () => ref
                                      .read(outfitsProvider.notifier)
                                      .rate(item, rating),
                                  icon: AnimatedScale(
                                    duration: const Duration(milliseconds: 200),
                                    scale: rating <= item.rating ? 1.1 : 1,
                                    child: Icon(
                                      rating <= item.rating
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: palette.rating,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            switch (item.rating) {
                              0 => 'Toca una estrella para calificarlo.',
                              1 || 2 => 'Gracias, ANNIE lo tendrá en cuenta para sugerirte mejor.',
                              3 => '¡Bien! Un look que funciona.',
                              4 => '¡Te queda genial! ✨',
                              _ => '¡Un favorito absoluto! 💜',
                            },
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AnnieSurface(
                      gradient: AppGradients.soft(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AnnieSectionHeader(
                            title: '¿Por qué funciona?',
                            icon: Icons.lightbulb_outline_rounded,
                          ),
                          // Razones calculadas con las prendas; cuando exista
                          // el análisis con IA, su explicación irá aquí.
                          for (final (icon, text) in outfitReasons(
                            item,
                            pieces,
                          ))
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.regular,
                              ),
                              child: Row(
                                children: [
                                  AnnieIconBubble(
                                    icon: icon,
                                    size: 36,
                                    iconSize: 18,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                  const SizedBox(width: AppSpacing.regular),
                                  Expanded(
                                    child: Text(
                                      text,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnnieSectionHeader(
                      title: 'Prendas del look',
                      icon: Icons.checkroom_rounded,
                    ),
                    for (final garment in pieces)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _PieceRow(
                          garment: garment,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.garmentDetail,
                            arguments: garment.id,
                          ),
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

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Outfit outfit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar “${outfit.name}”?'),
        content: const Text(
          'Las prendas no se borran; solo esta combinación y su historial de uso.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              minimumSize: const Size(0, 40),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(outfitsProvider.notifier).delete(outfit);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('“${outfit.name}” se eliminó.')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar el outfit: $error')),
      );
    }
  }
}

enum _OutfitAction { edit, delete }

/// Avatar con el outfit puesto o collage de sus prendas.
class _OutfitVisual extends StatefulWidget {
  const _OutfitVisual({required this.pieces});

  final List<Garment> pieces;

  @override
  State<_OutfitVisual> createState() => _OutfitVisualState();
}

class _OutfitVisualState extends State<_OutfitVisual> {
  bool _avatar = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AnniePillTabs<bool>(
            selected: _avatar,
            onSelected: (value) => setState(() => _avatar = value),
            tabs: const [
              (
                value: true,
                label: 'En mi avatar',
                icon: Icons.accessibility_new_rounded,
                count: null,
              ),
              (
                value: false,
                label: 'Prendas',
                icon: Icons.grid_view_rounded,
                count: null,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _avatar
              ? Container(
                  key: const ValueKey('avatar'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  decoration: BoxDecoration(
                    gradient: AppGradients.soft(context),
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                  ),
                  child: Center(
                    // Alto limitado para que en el celular quepa con la
                    // información.
                    child: SizedBox(
                      height: 420,
                      child: AvatarView(garments: widget.pieces),
                    ),
                  ),
                )
              : Container(
                  key: const ValueKey('collage'),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    gradient: AppGradients.soft(context),
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                  ),
                  child: OutfitCollage(garments: widget.pieces, aspectRatio: 1),
                ),
        ),
      ],
    );
  }
}

/// Nombre del outfit, etiquetas y botón de favorito.
class _TitleCard extends StatelessWidget {
  const _TitleCard({
    required this.outfit,
    required this.pieces,
    required this.onFavorite,
  });

  final Outfit outfit;
  final List<Garment> pieces;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AnnieColors>()!;
    return AnnieSurface(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(outfit.name, style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AnnieTag(
                      label: outfit.occasion.label,
                      icon: occasionIcon(outfit.occasion),
                    ),
                    AnnieTag(
                      label:
                          '${pieces.length} ${pieces.length == 1 ? 'prenda' : 'prendas'}',
                      icon: Icons.checkroom_rounded,
                      color: theme.colorScheme.tertiary,
                    ),
                    if (outfit.origin == OutfitOrigin.recommended)
                      AnnieTag(
                        label: 'Sugerido por ANNIE',
                        icon: Icons.auto_awesome,
                        color: palette.warning,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Material(
            color: outfit.favorite
                ? palette.favorite
                : palette.favorite.withValues(alpha: 0.12),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: outfit.favorite
                  ? 'Quitar de favoritos'
                  : 'Agregar a favoritos',
              onPressed: onFavorite,
              iconSize: 26,
              constraints: const BoxConstraints.tightFor(width: 52, height: 52),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  outfit.favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(outfit.favorite),
                  color: outfit.favorite ? Colors.white : palette.favorite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fila de una prenda del outfit: miniatura, nombre y categoría.
class _PieceRow extends StatelessWidget {
  const _PieceRow({required this.garment, required this.onTap});

  final Garment garment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<AnnieColors>()!;
    final categoryColor = palette.category(garment.category);
    return AnnieSurface(
      onTap: onTap,
      radius: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: GarmentMedia(garment: garment, square: true),
          ),
          const SizedBox(width: AppSpacing.regular),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  garment.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Flexible(
                      child: AnnieTag(
                        label: garment.category.shortLabel,
                        color: categoryColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: garment.colors.first.value,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        garment.colors.first.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!garment.isAvailable)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: Icon(
                garment.status.icon,
                size: 18,
                color: palette.warning,
              ),
            ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// "Me lo puse hoy", "Planear para mañana" y el historial de uso.
class _DailyActions extends ConsumerWidget {
  const _DailyActions({
    required this.outfit,
    required this.wornToday,
    required this.plannedTomorrow,
    required this.otherPlanTomorrow,
    required this.wears,
    required this.unavailable,
  });

  final Outfit outfit;
  final bool wornToday;
  final bool plannedTomorrow;
  final bool otherPlanTomorrow;
  final List<OutfitWear> wears;
  final List<Garment> unavailable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final today = CalendarDay.today();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: wornToday
                  ? FilledButton.icon(
                      onPressed: () => ref
                          .read(wearsProvider.notifier)
                          .toggle(outfit.id, today),
                      icon: const Icon(Icons.check_circle_rounded),
                      label: const Text('Puesto hoy'),
                    )
                  : FilledButton.tonalIcon(
                      onPressed: () => ref
                          .read(wearsProvider.notifier)
                          .toggle(outfit.id, today),
                      icon: const Icon(Icons.checkroom_outlined),
                      label: const Text('Me lo puse hoy'),
                    ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _togglePlan(context, ref),
                icon: Icon(
                  plannedTomorrow
                      ? Icons.event_available
                      : Icons.event_outlined,
                ),
                label: Text(plannedTomorrow ? 'Para mañana' : 'Planear mañana'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Icon(
              Icons.history_rounded,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                wearSummary(wears, today),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.history),
              child: const Text('Ver historial'),
            ),
          ],
        ),
        if (unavailable.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AnnieNotice(
            icon: Icons.local_laundry_service_outlined,
            message: [
              for (final g in unavailable)
                '${g.name}: ${g.status.label.toLowerCase()}',
            ].join(' · '),
          ),
        ],
      ],
    );
  }

  Future<void> _togglePlan(BuildContext context, WidgetRef ref) async {
    final tomorrow = CalendarDay.today().addDays(1);
    final plans = ref.read(plansProvider.notifier);
    if (plannedTomorrow) {
      await plans.clear(tomorrow);
      return;
    }
    await plans.setPlan(tomorrow, outfit.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          otherPlanTomorrow
              ? 'Cambiaste el outfit de mañana por “${outfit.name}”.'
              : '“${outfit.name}” quedó listo para mañana.',
        ),
      ),
    );
  }
}

/// Texto como "Usado 3 veces · la última hace 2 días".
String wearSummary(List<OutfitWear> wears, CalendarDay today) {
  if (wears.isEmpty) return 'Aún no lo has registrado como puesto.';
  final last = wears
      .map((w) => w.day)
      .reduce((a, b) => a.compareTo(b) > 0 ? a : b);
  final days = last.daysUntil(today);
  final when = switch (days) {
    0 => 'hoy',
    1 => 'ayer',
    _ when days < 0 => 'el ${last.day}/${last.month}',
    _ => 'hace $days días',
  };
  final times = wears.length == 1 ? '1 vez' : '${wears.length} veces';
  return 'Usado $times · la última $when';
}

/// Razones simples (sin IA) de por qué un outfit funciona, a partir de sus
/// prendas.
List<(IconData, String)> outfitReasons(Outfit outfit, List<Garment> pieces) {
  if (pieces.isEmpty) {
    return const [(Icons.info_outline, 'Este outfit ya no tiene prendas.')];
  }
  String list(Iterable<String> items) {
    final values = items.toList();
    if (values.length <= 1) return values.join();
    return '${values.sublist(0, values.length - 1).join(', ')} y ${values.last}';
  }

  final reasons = <(IconData, String)>[];
  final forOccasion = pieces.where(
    (g) => g.occasions.contains(outfit.occasion),
  );
  reasons.add((
    Icons.event_outlined,
    forOccasion.length == pieces.length
        ? 'Todas las prendas son aptas para ${outfit.occasion.label.toLowerCase()}.'
        : '${forOccasion.length} de ${pieces.length} prendas son aptas para '
              '${outfit.occasion.label.toLowerCase()}.',
  ));

  final shared = Season.values.where(
    (season) => pieces.every((g) => g.seasons.contains(season)),
  );
  if (shared.isNotEmpty) {
    reasons.add((
      Icons.wb_sunny_outlined,
      shared.length == Season.values.length
          ? 'Sirve en cualquier temporada.'
          : 'Ideal para ${list(shared.map((s) => s.label.toLowerCase()))}.',
    ));
  }

  final colors = {for (final g in pieces) g.colors.first};
  reasons.add((
    Icons.palette_outlined,
    colors.length == 1
        ? 'Monocromático en ${colors.first.label.toLowerCase()}.'
        : 'Paleta de ${colors.length} colores: '
              '${list(colors.map((c) => c.label.toLowerCase()))}.',
  ));
  return reasons;
}
