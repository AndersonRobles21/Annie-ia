import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/data/ids.dart';
import '../../../core/state/navigation_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../avatar/avatar_providers.dart';
import '../../avatar/domain/avatar_style.dart';
import '../../avatar/presentation/avatar_view.dart';
import '../../outfits/domain/outfit.dart';
import '../../outfits/domain/outfit_calendar.dart';
import '../../profile/domain/annie_profile.dart';
import '../../recommendations/domain/outfit_recommender.dart';
import '../../wardrobe/domain/garment.dart';
import '../../weather/domain/weather.dart';
import '../../weather/weather_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Clima elegido a mano; solo cuenta si [_weatherOverridden].
  WeatherKind? _manualWeather;
  bool _weatherOverridden = false;
  bool _adjustOpen = false;
  Mood? _mood;
  int _ideaIndex = 0;

  /// Clima que usan las sugerencias: el elegido a mano o, si no, el del
  /// pronóstico de la ciudad guardada.
  WeatherKind? get _weather => _weatherOverridden
      ? _manualWeather
      : ref.read(todayForecastProvider).value?.kind;

  @override
  Widget build(BuildContext context) {
    final garments = ref.watch(garmentsProvider);
    final outfits = ref.watch(outfitsProvider);
    final profile = ref.watch(profileProvider);
    // Se observan para refrescar "Para hoy" al registrar usos o planes.
    ref
      ..watch(wearsProvider)
      ..watch(plansProvider)
      ..watch(feedbackProvider)
      ..watch(todayForecastProvider);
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
            _weatherCard(context),
            const SizedBox(height: AppSpacing.md),
            _todayCard(context, outfits, garments),
            const SizedBox(height: AppSpacing.xs),
            _dayContext(context),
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
                          onTap: () =>
                              ref.read(selectedTabProvider.notifier).select(3),
                          child: Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerLowest,
                              child: Text(
                                initials,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      fontWeight: FontWeight.w700,
                                    ),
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
    final theme = Theme.of(context);
    final summary = _contextLabel();
    final adjusted = _weatherOverridden || _mood != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => setState(() => _adjustOpen = !_adjustOpen),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(Icons.tune, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ajustar mi día', style: theme.textTheme.titleSmall),
                      if (summary.isNotEmpty)
                        Text(
                          summary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (adjusted)
                  TextButton(
                    onPressed: () => setState(() {
                      _weatherOverridden = false;
                      _manualWeather = null;
                      _mood = null;
                      _ideaIndex = 0;
                    }),
                    child: const Text('Borrar'),
                  ),
                Icon(_adjustOpen ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
        if (_adjustOpen) ...[
          const SizedBox(height: AppSpacing.xs),
          Text('Clima', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final kind in WeatherKind.values)
                AnnieChoiceChip(
                  label: kind.label,
                  selected: _weather == kind,
                  leading: Icon(kind.icon, size: 18),
                  onSelected: (selected) => setState(() {
                    _weatherOverridden = true;
                    _manualWeather = selected ? kind : null;
                    _ideaIndex = 0;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('¿Cómo te sientes?', style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final mood in Mood.values)
                AnnieChoiceChip(
                  label: mood.label,
                  selected: _mood == mood,
                  onSelected: (selected) => setState(() {
                    _mood = selected ? mood : null;
                    _ideaIndex = 0;
                  }),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// Tarjeta del pronóstico de la ciudad guardada, o cómo configurarla.
  Widget _weatherCard(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final city = ref.watch(weatherCityProvider).value;
    final forecast = ref.watch(todayForecastProvider);

    Widget shell({required Widget child}) => Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppGradients.soft(context),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.soft(context),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onPrimaryContainer),
        child: IconTheme.merge(
          data: IconThemeData(color: scheme.onPrimaryContainer),
          child: child,
        ),
      ),
    );

    Widget badge(IconData icon) => Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest.withValues(alpha: 0.7),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 28, color: scheme.primary),
    );

    Widget message(IconData icon, String title, String text, Widget action) =>
        shell(
          child: Row(
            children: [
              badge(icon),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(text, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              action,
            ],
          ),
        );

    if (city == null) {
      return message(
        Icons.location_on_outlined,
        'Clima de tu ciudad',
        'Configúrala para que ANNIE sugiera según el pronóstico.',
        TextButton(
          onPressed: () => ref.read(selectedTabProvider.notifier).select(3),
          child: const Text('Configurar'),
        ),
      );
    }
    return forecast.when(
      loading: () => message(
        Icons.cloud_sync_outlined,
        city.name,
        'Consultando el clima…',
        const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, stackTrace) => message(
        Icons.cloud_off_outlined,
        city.name,
        'No se pudo consultar el clima. Puedes elegirlo abajo.',
        TextButton(
          onPressed: () => ref.invalidate(todayForecastProvider),
          child: const Text('Reintentar'),
        ),
      ),
      data: (today) {
        if (today == null) return const SizedBox.shrink();
        final details = [
          today.kind.label,
          if (today.precipitationProbability > 0)
            '${today.precipitationProbability}% de lluvia',
        ].join(' · ');
        return shell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  badge(today.kind.icon),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          city.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(details, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${today.currentTemperature.round()}°',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '↑ ${today.maxTemperature.round()}°  ↓ ${today.minTemperature.round()}°',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              if (_weatherOverridden) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Elegiste otro clima para tus sugerencias.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _weatherOverridden = false;
                        _manualWeather = null;
                        _ideaIndex = 0;
                      }),
                      child: const Text('Usar pronóstico'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// Prefijo de id de las ideas generadas que aún no se han guardado.
  static const _suggestionPrefix = 'suggestion:';

  static bool _isUnsaved(Outfit outfit) =>
      outfit.id.startsWith(_suggestionPrefix);

  /// Outfits para la tarjeta "Para hoy": primero el planeado para hoy y lo
  /// que ya te pusiste hoy; luego las ideas del recomendador (con el clima,
  /// el ánimo y lo aprendido de tus "me gusta / no me gusta"). Las ideas que
  /// no coinciden con un outfit guardado son temporales hasta que las uses.
  List<Outfit> _todayCandidates(List<Outfit> outfits, List<Garment> garments) {
    final today = CalendarDay.today();
    final planId = ref.read(plansProvider.notifier).planFor(today)?.outfitId;
    final wears = ref.read(wearsProvider).value ?? const <OutfitWear>[];
    final feedback = ref.read(feedbackProvider).value ?? const [];

    // Lo que ya te pusiste hoy se queda en la tarjeta (no salta a otra idea
    // al tocar "Me lo puse").
    final wornToday = {
      for (final w in wears)
        if (w.day == today) w.outfitId,
    };
    final pinned = [
      for (final outfit in outfits)
        if (outfit.id == planId) outfit,
      for (final outfit in outfits)
        if (wornToday.contains(outfit.id) && outfit.id != planId) outfit,
    ];
    final pinnedIds = {for (final o in pinned) o.id};
    final byId = {for (final o in outfits) o.id: o};
    final suggestions = OutfitRecommender(
      garments: garments,
      weather: _weather,
      mood: _mood,
      feedback: feedback,
      outfits: outfits,
      wears: wears,
      today: today,
    ).recommend();
    final ideas = [...pinned];
    for (final suggestion in suggestions) {
      final existing = byId[suggestion.existingOutfitId];
      if (existing != null) {
        if (!pinnedIds.contains(existing.id)) ideas.add(existing);
        continue;
      }
      ideas.add(
        Outfit(
          id: '$_suggestionPrefix${suggestion.key}',
          name: suggestion.name,
          garmentIds: suggestion.garmentIds,
          occasion: suggestion.occasion,
          origin: OutfitOrigin.recommended,
          createdAt: DateTime.now(),
        ),
      );
    }
    return ideas;
  }

  /// Guarda una idea temporal como outfit sugerido y devuelve el guardado.
  /// Si ya estaba guardada, la devuelve tal cual.
  Future<Outfit> _ensureSaved(Outfit outfit) async {
    if (!_isUnsaved(outfit)) return outfit;
    return ref
        .read(outfitsProvider.notifier)
        .save(outfit.copyWith(id: newId(), createdAt: DateTime.now()));
  }

  /// Deja la tarjeta mostrando [outfitId] tras reordenarse la lista.
  void _focusIdea(String outfitId) {
    final outfits = ref.read(outfitsProvider).value ?? const <Outfit>[];
    final garments = ref.read(garmentsProvider).value ?? const <Garment>[];
    final index = _todayCandidates(
      outfits,
      garments,
    ).indexWhere((o) => o.id == outfitId);
    if (index >= 0) setState(() => _ideaIndex = index);
  }

  Future<void> _rate(Outfit outfit, bool liked) async {
    final feedback = ref.read(feedbackProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final ids = outfit.garmentIds;
    final previous = feedback.likedFor(ids);
    if (previous == liked) {
      // Tocar de nuevo el mismo botón quita la valoración.
      await feedback.clear(ids);
      return;
    }
    Outfit? created;
    if (liked) {
      // Lo que te gusta se guarda en tus outfits (filtro "Sugeridos").
      final saved = await _ensureSaved(outfit);
      if (saved.id != outfit.id) created = saved;
    }
    await feedback.set(ids, liked);
    if (!mounted) return;
    if (liked) {
      _focusIdea(created?.id ?? outfit.id);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            liked
                ? 'Guardado en tus outfits. Te propondré más ideas así.'
                : 'Entendido: no volveré a proponer esta combinación.',
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () async {
              if (previous == null) {
                await feedback.clear(ids);
              } else {
                await feedback.set(ids, previous);
              }
              if (created != null) {
                await ref.read(outfitsProvider.notifier).delete(created);
              }
            },
          ),
        ),
      );
  }

  Widget _todayCard(
    BuildContext context,
    List<Outfit> outfits,
    List<Garment> garments,
  ) {
    final today = CalendarDay.today();
    final planId = ref.read(plansProvider.notifier).planFor(today)?.outfitId;
    final suggestions = _todayCandidates(outfits, garments);
    if (suggestions.isEmpty) {
      return Card(
        child: AnnieEmptyState(
          icon: Icons.auto_awesome_outlined,
          title: 'Aún no hay sugerencias',
          message: 'Agrega prendas para descubrir ideas de combinación.',
          actionLabel: 'Agregar prenda',
          onAction: () => Navigator.of(context).pushNamed(AppRoutes.addGarment),
        ),
      );
    }
    final outfit = suggestions[_ideaIndex % suggestions.length];
    final planned = outfit.id == planId;
    final items = _garmentsFor(outfit, garments);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final wornToday = ref
        .read(wearsProvider.notifier)
        .wasWornOn(outfit.id, today);
    final reason = _contextLabel();
    final liked = ref
        .read(feedbackProvider.notifier)
        .likedFor(outfit.garmentIds);

    Future<void> openOutfit() async {
      final navigator = Navigator.of(context);
      final saved = await _ensureSaved(outfit);
      if (!mounted) return;
      if (saved.id != outfit.id) _focusIdea(saved.id);
      await navigator.pushNamed(AppRoutes.outfitDetail, arguments: saved.id);
    }

    final actions = Row(
      children: [
        Expanded(
          child: wornToday
              ? FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: () =>
                      ref.read(wearsProvider.notifier).toggle(outfit.id, today),
                  icon: const Icon(Icons.check),
                  label: const Text('Puesto hoy'),
                )
              : FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: () async {
                    final saved = await _ensureSaved(outfit);
                    await ref
                        .read(wearsProvider.notifier)
                        .toggle(saved.id, today);
                    if (!context.mounted) return;
                    _focusIdea(saved.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Registrado: “${outfit.name}” hoy.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.checkroom_outlined),
                  label: const Text('Me lo puse'),
                ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton.outlined(
          tooltip: 'Ver outfit',
          onPressed: openOutfit,
          icon: const Icon(Icons.open_in_full),
        ),
        const SizedBox(width: AppSpacing.xs),
        IconButton.outlined(
          tooltip: 'Otra idea',
          onPressed: suggestions.length < 2
              ? null
              : () => setState(() => _ideaIndex++),
          icon: const Icon(Icons.refresh),
        ),
      ],
    );

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          outfit.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${outfit.occasion.label} · ${items.length} prendas',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (reason.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Pensado para: $reason',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
          ),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                '¿Te gusta esta idea?',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Me gusta',
              isSelected: liked == true,
              onPressed: () => _rate(outfit, true),
              icon: const Icon(Icons.thumb_up_outlined),
              selectedIcon: Icon(Icons.thumb_up, color: scheme.primary),
            ),
            IconButton(
              tooltip: 'No me gusta',
              isSelected: liked == false,
              onPressed: () => _rate(outfit, false),
              icon: const Icon(Icons.thumb_down_outlined),
              selectedIcon: Icon(Icons.thumb_down, color: scheme.error),
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: theme.brightness == Brightness.dark
            ? Border.all(color: scheme.outlineVariant)
            : null,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: AppShadows.soft(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        planned ? Icons.event_available : Icons.auto_awesome,
                        size: 14,
                        color: theme.colorScheme.onPrimary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          planned ? 'PLANEADO PARA HOY' : 'TU OUTFIT DE HOY',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (suggestions.length > 1)
                Text(
                  '${_ideaIndex % suggestions.length + 1} de ${suggestions.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              // En el celular la imagen va arriba a todo el ancho.
              final compact = constraints.maxWidth < 440;
              // El avatar del usuario con el outfit puesto, en su pose del
              // inicio (saludando, por defecto).
              final homePose =
                  (ref.watch(avatarStyleProvider).value ?? const AvatarStyle())
                      .homePose;
              final avatar = Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  gradient: AppGradients.soft(context),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: Center(
                  child: AvatarView(garments: items, pose: homePose),
                ),
              );
              final media = Semantics(
                button: true,
                label: 'Ver ${outfit.name}',
                child: GestureDetector(
                  onTap: openOutfit,
                  child: compact
                      ? SizedBox(
                          height: 250,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 3, child: avatar),
                              const SizedBox(width: AppSpacing.sm),
                              // Las prendas reales del outfit.
                              Expanded(
                                flex: 2,
                                child: Column(
                                  children: [
                                    for (final (i, garment)
                                        in items.take(4).indexed) ...[
                                      if (i > 0)
                                        const SizedBox(height: AppSpacing.xs),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          child: GarmentMedia(
                                            garment: garment,
                                            square: true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : SizedBox(width: 150, child: avatar),
                ),
              );
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    media,
                    const SizedBox(height: AppSpacing.md),
                    title,
                    const SizedBox(height: AppSpacing.md),
                    actions,
                  ],
                );
              }
              return SizedBox(
                height: 240,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    media,
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [title, const Spacer(), actions],
                      ),
                    ),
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
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.addGarment),
      ),
      (
        icon: Icons.auto_awesome_outlined,
        label: 'Crear\noutfit',
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.outfitBuilder),
      ),
      (
        icon: Icons.event_outlined,
        label: 'Planear\nmañana',
        onTap: () => _planTomorrow(context),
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
    final palette = Theme.of(context).extension<AnnieColors>()!;
    final tints = [
      Theme.of(context).colorScheme.primary,
      AppColors.rose,
      palette.categoryBottoms,
      palette.favorite,
    ];
    return Row(
      children: [
        for (final (index, item) in items.indexed)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: AppShadows.soft(context),
                ),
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
                          AnnieIconBubble(
                            icon: item.icon,
                            size: 46,
                            iconSize: 22,
                            color: tints[index],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            item.label,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(letterSpacing: 0),
                          ),
                        ],
                      ),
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
        gradient: AppGradients.heroFor(context),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: AppShadows.glow(AppColors.seed),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tu armario',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: palette.onHero),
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
                        child: ColoredBox(color: palette.category(entry.key)),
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
                      ref.read(selectedTabProvider.notifier).select(1);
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
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: textColor),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: textColor.withValues(alpha: 0.82)),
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
          icon: Icons.new_releases_outlined,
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
              clipBehavior: Clip.none,
              itemCount: garments.length > 8 ? 8 : garments.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppSpacing.regular),
              itemBuilder: (context, index) => SizedBox(
                width: 144,
                child: GarmentCard(
                  garment: garments.reversed.toList()[index],
                  onTap: () =>
                      _openGarment(context, garments.reversed.toList()[index]),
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
          icon: Icons.auto_awesome,
          actionLabel: 'Ver todas',
          onAction: () => ref.read(selectedTabProvider.notifier).select(2),
        ),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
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
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.outfitDetail, arguments: outfit.id),
                  onFavorite: () =>
                      ref.read(outfitsProvider.notifier).toggleFavorite(outfit),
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
    return [_weather?.label, _mood?.label].whereType<String>().join(' · ');
  }

  void _openGarment(BuildContext context, Garment garment) {
    Navigator.of(context)
        .pushNamed(AppRoutes.garmentDetail, arguments: garment.id);
  }

  /// Elige (o quita) el outfit de mañana.
  Future<void> _planTomorrow(BuildContext context) async {
    final tomorrow = CalendarDay.today().addDays(1);
    final outfits = ref.read(outfitsProvider).value ?? const <Outfit>[];
    final current = ref.read(plansProvider.notifier).planFor(tomorrow);
    if (outfits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Crea un outfit para poder planearlo.')),
      );
      return;
    }
    const clearValue = '';
    final choice = await showModalBottomSheet<String>(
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
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                '¿Qué te pondrás mañana?',
                style: Theme.of(context).textTheme.titleLarge,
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
                trailing: current?.outfitId == outfit.id
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(outfit.id),
              ),
            if (current != null)
              ListTile(
                leading: const Icon(Icons.event_busy_outlined),
                title: const Text('Quitar el plan de mañana'),
                onTap: () => Navigator.of(context).pop(clearValue),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final plans = ref.read(plansProvider.notifier);
    if (choice == clearValue) {
      await plans.clear(tomorrow);
      return;
    }
    await plans.setPlan(tomorrow, choice);
    if (!context.mounted) return;
    final name = outfits.firstWhere((o) => o.id == choice).name;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('“$name” quedó listo para mañana.')));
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
