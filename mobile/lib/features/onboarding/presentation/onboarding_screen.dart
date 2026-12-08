import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../avatar/avatar_providers.dart';
import '../../avatar/domain/avatar_look.dart';
import '../../avatar/domain/avatar_style.dart';
import '../../avatar/presentation/avatar_view.dart';
import '../../profile/domain/annie_profile.dart';
import '../../weather/presentation/city_search_dialog.dart';
import '../../weather/weather_providers.dart';
import '../onboarding_providers.dart';

enum _Finish { addGarment, demo, explore }

/// Bienvenida para usuarios nuevos: nombre, avatar, estilo, ciudad y, al
/// final, la primera prenda. Todo excepto el nombre se puede omitir y
/// cambiar después desde Perfil.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _stepCount = 5;

  final _pages = PageController();
  final _nameController = TextEditingController();
  final _styles = <StylePreference>{};
  final _colors = <GarmentColor>{};
  int _step = 0;
  String? _nameError;
  bool _finishing = false;

  String get _name =>
      _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');

  @override
  void dispose() {
    _pages.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
    _pages.animateToPage(
      step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_step == 0 && _name.length < 2) {
      setState(() => _nameError = 'Escribe al menos 2 caracteres.');
      return;
    }
    if (_step < _stepCount - 1) _goTo(_step + 1);
  }

  Future<void> _finish(_Finish action) async {
    setState(() => _finishing = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(profileProvider.notifier)
          .saveProfile(
            AnnieProfile(
              name: _name,
              email: ref.read(accountUserProvider).value?.email ?? '',
              memberSince: DateTime.now(),
              styles: Set.of(_styles),
              favoriteColors: Set.of(_colors),
            ),
          );
      if (action == _Finish.demo) {
        await ref.read(annieRepositoryProvider).addDemoData();
        ref
          ..invalidate(garmentsProvider)
          ..invalidate(outfitsProvider);
      }
      // Desde aquí esta pantalla se reemplaza por la app.
      await ref.read(onboardedProvider.notifier).complete();
      if (action == _Finish.addGarment) {
        navigator.pushNamed(AppRoutes.addGarment);
      }
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo guardar tu perfil: $error')),
      );
      if (mounted) setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _step == _stepCount - 1;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) _goTo(_step - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: _step > 0
                              ? IconButton(
                                  tooltip: 'Atrás',
                                  onPressed: _finishing
                                      ? null
                                      : () => _goTo(_step - 1),
                                  icon: const Icon(Icons.arrow_back),
                                )
                              : null,
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: (_step + 1) / _stepCount,
                              minHeight: 6,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHigh,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          '${_step + 1} de $_stepCount',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _nameStep(context),
                        _avatarStep(context),
                        _styleStep(context),
                        _cityStep(context),
                        _wardrobeStep(context),
                      ],
                    ),
                  ),
                  if (!last)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: FilledButton(
                        onPressed: _next,
                        child: Text(_step == 0 ? 'Empezar' : 'Continuar'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Estructura común de cada paso.
  Widget _stepLayout(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.regular),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(
                icon,
                color: theme.colorScheme.onPrimaryContainer,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ...children,
        ],
      ),
    );
  }

  Widget _nameStep(BuildContext context) => _stepLayout(
    context,
    icon: Icons.waving_hand_outlined,
    title: 'Te damos la bienvenida a ANNIE',
    subtitle:
        'Tu armario inteligente: organiza tu ropa, arma outfits y recibe '
        'sugerencias según el clima y tu estilo. Primero, ¿cómo te llamas?',
    children: [
      TextField(
        controller: _nameController,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (_nameError != null) setState(() => _nameError = null);
        },
        onSubmitted: (_) => _next(),
        decoration: InputDecoration(
          labelText: 'Tu nombre',
          errorText: _nameError,
        ),
      ),
    ],
  );

  Widget _avatarStep(BuildContext context) {
    final theme = Theme.of(context);
    final style = ref.watch(avatarStyleProvider).value ?? const AvatarStyle();
    return _stepLayout(
      context,
      icon: Icons.face_retouching_natural_outlined,
      title: 'Crea tu avatar',
      subtitle:
          'Tu avatar se pondrá los outfits para que veas cómo combinan. '
          'Hazlo parecido a ti: cuerpo, cara, pelo y pose.',
      children: [
        Center(
          child: Container(
            width: 190,
            height: 250,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: AppShadows.soft(context),
            ),
            child: AvatarFigure(
              look: AvatarLook.fromGarments(const []),
              style: style,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.avatar),
          icon: const Icon(Icons.edit_outlined),
          label: Text(
            style.gender == null
                ? 'Personalizar mi avatar'
                : 'Seguir personalizando',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _laterHint(context),
      ],
    );
  }

  Widget _styleStep(BuildContext context) => _stepLayout(
    context,
    icon: Icons.style_outlined,
    title: 'Tu estilo',
    subtitle:
        'Elige los estilos y colores con los que más te identificas. ANNIE '
        'los usará para sugerirte outfits.',
    children: [
      Text('Estilos', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final style in StylePreference.values)
            AnnieChoiceChip(
              label: style.label,
              selected: _styles.contains(style),
              onSelected: (selected) => setState(
                () => selected ? _styles.add(style) : _styles.remove(style),
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.xl),
      Text('Colores favoritos', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final color in GarmentColor.values)
            FilterChip(
              avatar: CircleAvatar(backgroundColor: color.value, radius: 9),
              label: Text(color.label),
              selected: _colors.contains(color),
              onSelected: (selected) => setState(
                () => selected ? _colors.add(color) : _colors.remove(color),
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      _laterHint(context),
    ],
  );

  Widget _cityStep(BuildContext context) {
    final theme = Theme.of(context);
    final city = ref.watch(weatherCityProvider).value;
    return _stepLayout(
      context,
      icon: Icons.wb_sunny_outlined,
      title: '¿Dónde vives?',
      subtitle:
          'Con el pronóstico de tu ciudad, ANNIE te sugiere qué ponerte cada '
          'día. Solo se envía el nombre de la ciudad (Open-Meteo, gratuito).',
      children: [
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            leading: const Icon(Icons.location_city_outlined),
            title: Text(city?.name ?? 'Elegir mi ciudad'),
            subtitle: Text(city == null ? 'Toca para buscarla' : city.fullName),
            trailing: Icon(
              city == null ? Icons.search : Icons.check_circle,
              color: city == null ? null : theme.colorScheme.primary,
            ),
            onTap: () => CitySearchDialog.chooseAndSave(context, ref),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _laterHint(context),
      ],
    );
  }

  Widget _wardrobeStep(BuildContext context) {
    final firstName = _name.split(' ').first;
    return _stepLayout(
      context,
      icon: Icons.checkroom_outlined,
      title: firstName.isEmpty ? '¡Todo listo!' : '¡Todo listo, $firstName!',
      subtitle:
          'Ahora llena tu armario. Toma una foto de una prenda y ANNIE '
          'reconoce el tipo, los colores y la temporada por ti; tú solo '
          'revisas y guardas.',
      children: [
        FilledButton.icon(
          onPressed: _finishing ? null : () => _finish(_Finish.addGarment),
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Agregar mi primera prenda'),
        ),
        const SizedBox(height: AppSpacing.regular),
        OutlinedButton.icon(
          onPressed: _finishing ? null : () => _finish(_Finish.demo),
          icon: const Icon(Icons.auto_awesome_outlined),
          label: const Text('Explorar con prendas de ejemplo'),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Las prendas de ejemplo se pueden quitar después desde Perfil.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: _finishing ? null : () => _finish(_Finish.explore),
          child: const Text('Ir al inicio'),
        ),
      ],
    );
  }

  Widget _laterHint(BuildContext context) => Text(
    'Puedes omitir este paso y cambiarlo cuando quieras desde Perfil.',
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}
