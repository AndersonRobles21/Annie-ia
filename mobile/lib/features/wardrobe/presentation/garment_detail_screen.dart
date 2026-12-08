import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../avatar/presentation/avatar_view.dart';
import '../../outfits/domain/outfit.dart';
import '../../outfits/domain/outfit_calendar.dart';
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
          if (garments.value case final items?)
            for (final garment in items.where((g) => g.id == garmentId))
              PopupMenuButton<_GarmentAction>(
                tooltip: 'Más opciones',
                onSelected: (action) => switch (action) {
                  _GarmentAction.edit => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.editGarment, arguments: garment.id),
                  _GarmentAction.delete => _confirmDelete(
                    context,
                    ref,
                    garment,
                    outfits.value ?? const [],
                  ),
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _GarmentAction.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Editar'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _GarmentAction.delete,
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
            final relatedOutfits =
                outfits.value
                    ?.where((outfit) => outfit.garmentIds.contains(item.id))
                    .toList() ??
                const <Outfit>[];
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final media = ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: GarmentMedia(
                    garment: item,
                    square: true,
                    fullSize: true,
                  ),
                );
                final details = _garmentDetails(
                  context,
                  ref,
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

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Garment garment,
    List<Outfit> outfits,
  ) async {
    final using = outfits.where((o) => o.garmentIds.contains(garment.id));
    final emptied = using.where((o) => o.garmentIds.length == 1).length;
    final message = StringBuffer(
      'Se eliminarán la prenda y su foto de este dispositivo.',
    );
    if (using.isNotEmpty) {
      message.write(
        using.length == 1
            ? ' También se quitará de 1 outfit.'
            : ' También se quitará de ${using.length} outfits.',
      );
    }
    if (emptied > 0) {
      message.write(
        emptied == 1
            ? ' 1 outfit se quedará sin prendas y se eliminará.'
            : ' $emptied outfits se quedarán sin prendas y se eliminarán.',
      );
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar “${garment.name}”?'),
        content: Text(message.toString()),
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
      await ref.read(garmentsProvider.notifier).delete(garment);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('“${garment.name}” se eliminó.')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar la prenda: $error')),
      );
    }
  }

  Widget _garmentDetails(
    BuildContext context,
    WidgetRef ref,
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
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        _UsageRow(garment: garment),
        const SizedBox(height: AppSpacing.xl),
        _Attribute(
          title: 'Disponibilidad',
          child: SegmentedButton<GarmentStatus>(
            showSelectedIcon: false,
            segments: [
              for (final status in GarmentStatus.values)
                ButtonSegment(
                  value: status,
                  icon: Icon(status.icon, size: 18),
                  label: Text(status.label),
                ),
            ],
            selected: {garment.status},
            onSelectionChanged: (selection) => ref
                .read(garmentsProvider.notifier)
                .setStatus(garment, selection.first),
          ),
        ),
        if (!garment.isAvailable) ...[
          const SizedBox(height: AppSpacing.sm),
          AnnieNotice(
            icon: garment.status.icon,
            message:
                'Mientras esté ${garment.status.label.toLowerCase()}, ANNIE no la incluirá en las sugerencias del día.',
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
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
                  _Attribute(title: 'Notas', child: Text(garment.notes)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () =>
              Navigator.of(context)
                  .pushNamed(AppRoutes.outfitBuilder, arguments: garment.id),
          icon: const Icon(Icons.auto_awesome_outlined),
          label: const Text('Crear outfit con esta prenda'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (context) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      garment.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: SizedBox(
                        height: 380,
                        child: AvatarView(garments: [garment]),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AnnieNotice(
                      icon: Icons.palette_outlined,
                      message: 'Tu avatar se viste con una ilustración de la prenda pintada con su color. Cambia su apariencia en Perfil › Tu avatar.',
                    ),
                  ],
                ),
              ),
            ),
          ),
          icon: const Icon(Icons.accessibility_new),
          label: const Text('Ver en mi avatar'),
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
              onTap: () =>
                  Navigator.of(context)
                      .pushNamed(AppRoutes.outfitDetail, arguments: outfit.id),
            ),
      ],
    );
  }
}

enum _GarmentAction { edit, delete }

/// "Usada 5 veces · la última hace 3 días" y aviso si está olvidada.
class _UsageRow extends ConsumerWidget {
  const _UsageRow({required this.garment});

  final Garment garment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final usage = ref.watch(garmentUsageProvider)[garment.id];
    final today = CalendarDay.today();
    final forgotten = forgottenDays(garment, usage, today);
    final String text;
    if (usage == null || usage.count == 0) {
      text = 'Aún no la has registrado en un outfit puesto.';
    } else {
      final days = usage.lastWorn!.daysUntil(today);
      final when = switch (days) {
        0 => 'hoy',
        1 => 'ayer',
        _ => 'hace $days días',
      };
      final times = usage.count == 1 ? '1 vez' : '${usage.count} veces';
      text = 'Usada $times · la última $when';
    }
    final highlight = forgotten != null;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: highlight
            ? theme.colorScheme.tertiaryContainer
            : theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(
            highlight ? Icons.hourglass_empty : Icons.insights_outlined,
            size: 20,
            color: highlight
                ? theme.colorScheme.onTertiaryContainer
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              highlight
                  ? '$text. Lleva $forgotten días sin usarse: ¿la incluyes hoy?'
                  : text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: highlight ? theme.colorScheme.onTertiaryContainer : null,
              ),
            ),
          ),
        ],
      ),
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
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: tagColor, letterSpacing: 0),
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
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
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
