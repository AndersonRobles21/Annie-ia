import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../weather/presentation/city_search_dialog.dart';
import '../../weather/weather_providers.dart';
import '../../../app/router.dart';
import '../../account/account_providers.dart';
import '../../add_garment/presentation/photo_guide.dart';
import '../../avatar/avatar_providers.dart';
import '../../avatar/domain/avatar_look.dart';
import '../../avatar/domain/avatar_style.dart';
import '../../avatar/presentation/avatar_view.dart';
import '../domain/annie_profile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final garments = ref.watch(garmentsProvider);
    final outfits = ref.watch(outfitsProvider);
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AnnieEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'No pudimos cargar tu perfil',
        message: 'Inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => ref.invalidate(profileProvider),
      ),
      data: (user) {
        final garmentItems = garments.value ?? const [];
        final outfitItems = outfits.value ?? const [];
        final favoriteCount =
            garmentItems.where((garment) => garment.favorite).length +
            outfitItems.where((outfit) => outfit.favorite).length;
        final ratedCount = outfitItems
            .where((outfit) => outfit.rating > 0)
            .length;
        final themeMode = ref.watch(themeModeProvider);
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AnniePageHeader(
                      eyebrow: 'Tu espacio',
                      title: 'Perfil',
                    ),
                    AnnieGradientBanner(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                                child: CircleAvatar(
                                  radius: 32,
                                  backgroundColor: Colors.white,
                                  child: Text(
                                    _initials(user.name),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: AppColors.seed,
                                          fontFamily: 'serif',
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Hola, ${user.name.split(' ').first} 👋',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontFamily: 'serif',
                                          ),
                                    ),
                                    // Sin cuentas todavía, el perfil creado en la
                                    // bienvenida no tiene correo.
                                    if (user.email.isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        user.email,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Colors.white.withValues(
                                                alpha: 0.85,
                                              ),
                                            ),
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Miembro desde ${_formatDate(user.memberSince)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.85,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton.filled(
                                tooltip: 'Editar perfil',
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.2,
                                  ),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => _editName(context, ref, user),
                                icon: const Icon(Icons.edit_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              _Stat(
                                value: '${garmentItems.length}',
                                label: 'Prendas',
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              _Stat(
                                value: '${outfitItems.length}',
                                label: 'Outfits',
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              _Stat(
                                value: '$favoriteCount',
                                label: 'Favoritos',
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              _Stat(value: '$ratedCount', label: 'Calificados'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AnnieSectionHeader(
                              title: 'Apariencia',
                              icon: Icons.palette_outlined,
                            ),
                            SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text('Claro'),
                                  icon: Icon(Icons.light_mode_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text('Oscuro'),
                                  icon: Icon(Icons.dark_mode_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text('Sistema'),
                                  icon: Icon(Icons.contrast),
                                ),
                              ],
                              selected: {themeMode},
                              showSelectedIcon: false,
                              onSelectionChanged: (value) => ref
                                  .read(themeModeProvider.notifier)
                                  .set(value.first),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _AccountCard(),
                    const _AvatarCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const _WeatherCityCard(),
                    const SizedBox(height: AppSpacing.lg),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AnnieSectionHeader(
                              title: 'Tu estilo',
                              icon: Icons.style_outlined,
                            ),
                            Text(
                              'ANNIE lo tendrá en cuenta para personalizar tus sugerencias.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                for (final style in StylePreference.values)
                                  AnnieChoiceChip(
                                    label: style.label,
                                    selected: user.styles.contains(style),
                                    onSelected: (selected) {
                                      final styles = Set.of(user.styles);
                                      if (selected) {
                                        styles.add(style);
                                      } else {
                                        styles.remove(style);
                                      }
                                      ref
                                          .read(profileProvider.notifier)
                                          .saveProfile(
                                            user.copyWith(styles: styles),
                                          );
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AnnieSectionHeader(
                              title: 'Colores favoritos',
                              icon: Icons.color_lens_outlined,
                            ),
                            Text(
                              'ANNIE los tendrá en cuenta para personalizar tus sugerencias.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                for (final color in GarmentColor.values)
                                  FilterChip(
                                    avatar: CircleAvatar(
                                      backgroundColor: color.value,
                                      radius: 9,
                                    ),
                                    label: Text(color.label),
                                    selected: user.favoriteColors.contains(
                                      color,
                                    ),
                                    onSelected: (selected) {
                                      final colors = Set.of(
                                        user.favoriteColors,
                                      );
                                      if (selected) {
                                        colors.add(color);
                                      } else {
                                        colors.remove(color);
                                      }
                                      ref
                                          .read(profileProvider.notifier)
                                          .saveProfile(
                                            user.copyWith(
                                              favoriteColors: colors,
                                            ),
                                          );
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _DemoDataCard(),
                    Card(
                      child: ListTile(
                        leading: const AnnieIconBubble(
                          icon: Icons.photo_camera_outlined,
                        ),
                        title: const Text('Cómo fotografiar tus prendas'),
                        subtitle: const Text('Consejos para ropa y zapatos'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => showPhotoGuide(context),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const AnnieIconBubble(
                          icon: Icons.favorite_rounded,
                          color: AppColors.rose,
                        ),
                        title: const Text('Acerca de ANNIE'),
                        subtitle: const Text('Alcance de esta versión'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'ANNIE',
                          applicationVersion: 'Versión local',
                          children: const [
                            Text(
                              'Tus prendas, fotos y outfits se guardan en este dispositivo. Con una cuenta, tu perfil (nombre, estilo y colores) se guarda también en la nube; las prendas y fotos todavía no. Las sugerencias de outfits usan reglas sencillas (clima, temporada, disponibilidad, uso y tus «me gusta»).',
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              'El avatar es una ilustración con tu género, cuerpo y rasgos: viste plantillas de cada tipo de prenda con sus colores; no simula tallas ni caída de la ropa.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxxl),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    AnnieProfile profile,
  ) async {
    final controller = TextEditingController(text: profile.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar perfil'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nombre'),
          onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !context.mounted) return;
    if (name.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe al menos 2 caracteres.')),
      );
      return;
    }
    try {
      await ref
          .read(profileProvider.notifier)
          .saveProfile(profile.copyWith(name: name.trim()));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo actualizar el perfil: $error')),
      );
    }
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    ),
  );
}

String _initials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part[0].toUpperCase())
    .join();

String _formatDate(DateTime date) =>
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

/// Cuenta con la sesión iniciada y botón para cerrarla. No aparece si la
/// app se compiló sin Supabase.
class _AccountCard extends ConsumerWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authServiceProvider) == null) return const SizedBox.shrink();
    final account = ref.watch(accountUserProvider).value;
    if (account == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final email = account.email ?? '';
    final initial = email.isEmpty ? '?' : email[0].toUpperCase();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Cuenta', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.heroFor(context),
                    ),
                    child: Text(
                      initial,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.regular),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          email.isEmpty ? 'Sesión iniciada' : email,
                          style: theme.textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Sesión iniciada',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () => _signOut(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.logout),
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Tendrás que volver a iniciar sesión para usar ANNIE. Tus prendas '
          'y outfits se quedan en este dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(accountActionsProvider).signOut();
  }
}

/// Ciudad para el pronóstico del inicio.
class _WeatherCityCard extends ConsumerWidget {
  const _WeatherCityCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final city = ref.watch(weatherCityProvider).value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Clima', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'ANNIE consulta el pronóstico de tu ciudad (Open-Meteo, gratuito) '
              'para sugerir outfits. Solo se envía la ciudad elegida.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_city_outlined),
              title: Text(city?.name ?? 'Sin ciudad'),
              subtitle: Text(
                city == null ? 'Toca para elegir tu ciudad' : city.fullName,
              ),
              trailing: city == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: 'Quitar ciudad',
                      onPressed: () =>
                          ref.read(weatherCityProvider.notifier).setCity(null),
                      icon: const Icon(Icons.close),
                    ),
              onTap: () => _chooseCity(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseCity(BuildContext context, WidgetRef ref) async {
    await CitySearchDialog.chooseAndSave(context, ref);
  }
}

/// "Empezar mi armario": quita las prendas y outfits de ejemplo. Solo se
/// muestra mientras queden datos de ejemplo.
class _DemoDataCard extends ConsumerWidget {
  const _DemoDataCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garments = ref.watch(garmentsProvider).value ?? const [];
    final outfits = ref.watch(outfitsProvider).value ?? const [];
    final demoGarments = garments.where((g) => g.isDemo).length;
    final demoOutfits = outfits.where((o) => o.isDemo).length;
    if (demoGarments == 0 && demoOutfits == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Empezar mi armario', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Tienes $demoGarments prendas y $demoOutfits outfits de ejemplo. '
                'Quítalos para quedarte solo con lo tuyo; lo que hayas creado '
                'no se borra.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () => _confirm(context, ref),
                icon: const Icon(Icons.cleaning_services_outlined),
                label: const Text('Quitar datos de ejemplo'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Quitar los datos de ejemplo?'),
        content: const Text(
          'Se eliminarán las prendas y outfits de ejemplo y su historial. '
          'Tus propias prendas y outfits se conservan; si un outfit tuyo usa '
          'prendas de ejemplo, se quitarán de él.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(garmentsProvider.notifier).clearDemoData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Listo: tu armario quedó solo con lo tuyo.'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudieron quitar los datos: $error')),
      );
    }
  }
}

/// Vista previa del avatar y acceso a personalizarlo.
class _AvatarCard extends ConsumerWidget {
  const _AvatarCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final style = ref.watch(avatarStyleProvider).value ?? const AvatarStyle();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.avatar),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 84,
                height: 112,
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: AvatarFigure(
                  look: AvatarLook.fromGarments(const []),
                  style: style,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tu avatar', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      style.gender == null
                          ? 'Elige tu género y apariencia'
                          : '${style.gender!.label} · ${style.skin.label} · '
                                '${style.hairStyle.label}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Personalizar',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
