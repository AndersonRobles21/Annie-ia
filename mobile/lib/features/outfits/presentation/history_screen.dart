import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../wardrobe/domain/garment.dart';
import '../domain/outfit.dart';
import '../domain/outfit_calendar.dart';

/// Calendario de uso: qué outfit te pusiste cada día y qué tienes planeado.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.initialDay});

  /// Día seleccionado al abrir; por defecto, hoy.
  final CalendarDay? initialDay;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late CalendarDay _selected = widget.initialDay ?? CalendarDay.today();
  late CalendarDay _month = CalendarDay(_selected.year, _selected.month, 1);

  @override
  Widget build(BuildContext context) {
    final outfits = ref.watch(outfitsProvider);
    final garments = ref.watch(garmentsProvider);
    final wears = ref.watch(wearsProvider);
    final plans = ref.watch(plansProvider);
    final loading = [outfits, garments, wears, plans].any((v) => v.isLoading);
    final failed = [outfits, garments, wears, plans].any((v) => v.hasError);
    return Scaffold(
      appBar: AppBar(title: const Text('Historial')),
      body: SafeArea(
        top: false,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : failed
            ? AnnieEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'No pudimos cargar tu historial',
                message: 'Inténtalo de nuevo.',
                actionLabel: 'Reintentar',
                onAction: () => ref
                  ..invalidate(wearsProvider)
                  ..invalidate(plansProvider),
              )
            : _content(
                context,
                outfits.requireValue,
                garments.requireValue,
                wears.requireValue,
                plans.requireValue,
              ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    List<Outfit> outfits,
    List<Garment> garments,
    List<OutfitWear> wears,
    List<OutfitPlan> plans,
  ) {
    final byId = {for (final o in outfits) o.id: o};
    // Solo cuentan registros de outfits que todavía existen.
    final validWears = [
      for (final w in wears)
        if (byId.containsKey(w.outfitId)) w,
    ];
    final wornDays = {for (final w in validWears) w.day};
    final plannedDays = {
      for (final p in plans)
        if (byId.containsKey(p.outfitId)) p.day,
    };
    final dayWears = [
      for (final w in validWears)
        if (w.day == _selected) byId[w.outfitId]!,
    ];
    final dayPlan = plans
        .where((p) => p.day == _selected && byId.containsKey(p.outfitId))
        .map((p) => byId[p.outfitId]!)
        .firstOrNull;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MonthStats(month: _month, wears: validWears, outfits: byId),
                const SizedBox(height: AppSpacing.lg),
                _MonthCalendar(
                  month: _month,
                  selected: _selected,
                  wornDays: wornDays,
                  plannedDays: plannedDays,
                  onSelect: (day) => setState(() => _selected = day),
                  onChangeMonth: (delta) => setState(() {
                    _month = CalendarDay.fromDateTime(
                      DateTime(_month.year, _month.month + delta, 1),
                    );
                  }),
                ),
                const SizedBox(height: AppSpacing.xl),
                _DayDetail(
                  day: _selected,
                  worn: dayWears,
                  planned: dayPlan,
                  garments: garments,
                  onRecord: () => _pickOutfit(context, outfits, record: true),
                  onPlan: () => _pickOutfit(context, outfits, record: false),
                  onRemoveWear: (outfit) => ref
                      .read(wearsProvider.notifier)
                      .toggle(outfit.id, _selected),
                  onClearPlan: () =>
                      ref.read(plansProvider.notifier).clear(_selected),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Elige un outfit para registrarlo como puesto o planearlo en el día
  /// seleccionado.
  Future<void> _pickOutfit(
    BuildContext context,
    List<Outfit> outfits, {
    required bool record,
  }) async {
    if (outfits.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Primero crea un outfit.')));
      return;
    }
    final day = _selected;
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.xxl,
          ),
          children: [
            Text(
              record ? '¿Qué te pusiste?' : '¿Qué te pondrás?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.sm,
              ),
              child: Text(
                _capitalize(dayLabel(day)),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final outfit in outfits)
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.auto_awesome_outlined),
                ),
                title: Text(outfit.name),
                subtitle: Text(
                  '${outfit.occasion.label} · ${outfit.garmentIds.length} prendas',
                ),
                onTap: () => Navigator.of(context).pop(outfit.id),
              ),
          ],
        ),
      ),
    );
    if (id == null || !mounted) return;
    if (record) {
      final wears = ref.read(wearsProvider.notifier);
      if (!wears.wasWornOn(id, day)) await wears.toggle(id, day);
    } else {
      await ref.read(plansProvider.notifier).setPlan(day, id);
    }
  }
}

/// Resumen del mes visible.
class _MonthStats extends StatelessWidget {
  const _MonthStats({
    required this.month,
    required this.wears,
    required this.outfits,
  });

  final CalendarDay month;
  final List<OutfitWear> wears;
  final Map<String, Outfit> outfits;

  @override
  Widget build(BuildContext context) {
    final inMonth = [
      for (final w in wears)
        if (w.day.year == month.year && w.day.month == month.month) w,
    ];
    final days = {for (final w in inMonth) w.day}.length;
    final counts = <String, int>{};
    for (final w in inMonth) {
      counts[w.outfitId] = (counts[w.outfitId] ?? 0) + 1;
    }
    final top = counts.entries.isEmpty
        ? null
        : counts.entries.reduce((a, b) => b.value > a.value ? b : a);
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            value: '$days',
            label: days == 1 ? 'día registrado' : 'días registrados',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatTile(
            value: top == null ? '—' : outfits[top.key]!.name,
            label: top == null
                ? 'sin outfit más usado'
                : 'más usado (${top.value} ${top.value == 1 ? 'vez' : 'veces'})',
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Calendario mensual (semanas de lunes a domingo).
class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.selected,
    required this.wornDays,
    required this.plannedDays,
    required this.onSelect,
    required this.onChangeMonth,
  });

  final CalendarDay month;
  final CalendarDay selected;
  final Set<CalendarDay> wornDays;
  final Set<CalendarDay> plannedDays;
  final ValueChanged<CalendarDay> onSelect;
  final ValueChanged<int> onChangeMonth;

  static const _weekdays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = CalendarDay.today();
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1; // lunes = 0
    final cells = leading + daysInMonth;
    final rows = (cells / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mes anterior',
              onPressed: () => onChangeMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${_capitalize(monthNames[month.month - 1])} ${month.year}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Mes siguiente',
              onPressed: () => onChangeMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (final label in _weekdays)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: _dayCell(
                    context,
                    row * 7 + col - leading + 1,
                    daysInMonth,
                    today,
                  ),
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(color: theme.colorScheme.primary, filled: true),
            const SizedBox(width: AppSpacing.xs),
            Text('Puesto', style: theme.textTheme.bodySmall),
            const SizedBox(width: AppSpacing.lg),
            _LegendDot(color: theme.colorScheme.primary, filled: false),
            const SizedBox(width: AppSpacing.xs),
            Text('Planeado', style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }

  Widget _dayCell(
    BuildContext context,
    int dayNumber,
    int daysInMonth,
    CalendarDay today,
  ) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 48);
    }
    final theme = Theme.of(context);
    final day = CalendarDay(month.year, month.month, dayNumber);
    final isSelected = day == selected;
    final isToday = day == today;
    final worn = wornDays.contains(day);
    final planned = plannedDays.contains(day);
    final status = [
      if (worn) 'outfit registrado',
      if (planned) 'outfit planeado',
    ].join(', ');
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '$dayNumber de ${monthNames[month.month - 1]}'
          '${status.isEmpty ? '' : ', $status'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onSelect(day),
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? theme.colorScheme.primary : null,
                  border: isToday && !isSelected
                      ? Border.all(color: theme.colorScheme.primary)
                      : null,
                ),
                child: Text(
                  '$dayNumber',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                    fontWeight: isToday ? FontWeight.w600 : null,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 6,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (worn)
                      _LegendDot(
                        color: theme.colorScheme.primary,
                        filled: true,
                      ),
                    if (worn && planned) const SizedBox(width: 2),
                    if (planned)
                      _LegendDot(
                        color: theme.colorScheme.primary,
                        filled: false,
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
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: filled ? color : null,
      border: filled ? null : Border.all(color: color, width: 1.2),
    ),
  );
}

/// Lo que pasó (o pasará) el día seleccionado.
class _DayDetail extends StatelessWidget {
  const _DayDetail({
    required this.day,
    required this.worn,
    required this.planned,
    required this.garments,
    required this.onRecord,
    required this.onPlan,
    required this.onRemoveWear,
    required this.onClearPlan,
  });

  final CalendarDay day;
  final List<Outfit> worn;
  final Outfit? planned;
  final List<Garment> garments;
  final VoidCallback onRecord;
  final VoidCallback onPlan;
  final ValueChanged<Outfit> onRemoveWear;
  final VoidCallback onClearPlan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = CalendarDay.today();
    final isFuture = day.compareTo(today) > 0;
    final plan = planned;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_capitalize(dayLabel(day)), style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        if (!isFuture) ...[
          Text('Te pusiste', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          if (worn.isEmpty)
            Text(
              'No registraste ningún outfit este día.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final outfit in worn)
              _OutfitRow(
                outfit: outfit,
                garments: garments,
                trailing: IconButton(
                  tooltip: 'Quitar registro',
                  onPressed: () => onRemoveWear(outfit),
                  icon: const Icon(Icons.close),
                ),
              ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onRecord,
              icon: const Icon(Icons.add),
              label: Text(worn.isEmpty ? 'Registrar outfit' : 'Agregar otro'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (isFuture || plan != null) ...[
          Text('Planeado', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          if (plan == null)
            Text(
              'Sin plan para este día.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            _OutfitRow(
              outfit: plan,
              garments: garments,
              trailing: IconButton(
                tooltip: 'Quitar plan',
                onPressed: onClearPlan,
                icon: const Icon(Icons.close),
              ),
            ),
          if (isFuture) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onPlan,
                icon: const Icon(Icons.event_outlined),
                label: Text(plan == null ? 'Planear outfit' : 'Cambiar plan'),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _OutfitRow extends StatelessWidget {
  const _OutfitRow({
    required this.outfit,
    required this.garments,
    required this.trailing,
  });

  final Outfit outfit;
  final List<Garment> garments;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final pieces = [
      for (final id in outfit.garmentIds) ...garments.where((g) => g.id == id),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 56,
        height: 56,
        child: OutfitCollage(garments: pieces),
      ),
      title: Text(outfit.name),
      subtitle: Text('${outfit.occasion.label} · ${pieces.length} prendas'),
      trailing: trailing,
      onTap: () =>
          Navigator.of(context)
              .pushNamed(AppRoutes.outfitDetail, arguments: outfit.id),
    );
  }
}

const monthNames = [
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

const _weekdayNames = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

/// "hoy", "mañana", "ayer" o "martes 2 de diciembre".
String dayLabel(CalendarDay day) {
  final diff = CalendarDay.today().daysUntil(day);
  final relative = switch (diff) {
    0 => 'hoy, ',
    1 => 'mañana, ',
    -1 => 'ayer, ',
    _ => '',
  };
  final weekday = _weekdayNames[day.toDateTime().weekday - 1];
  return '$relative$weekday ${day.day} de ${monthNames[day.month - 1]}';
}

String _capitalize(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
