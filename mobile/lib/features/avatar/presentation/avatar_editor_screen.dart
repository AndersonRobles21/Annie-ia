import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../wardrobe/domain/garment.dart';
import '../avatar_providers.dart';
import '../domain/avatar_look.dart';
import '../domain/avatar_style.dart';
import 'avatar_view.dart';
import 'avatar_zoom_screen.dart';

enum _Tab { body, face, hair, pose }

/// Personalización del avatar para que se parezca al usuario: género,
/// cuerpo (con deslizadores de proporciones), cara, pelo y pose. Los cambios
/// se ven al momento pero solo se guardan al tocar «Confirmar».
class AvatarEditorScreen extends ConsumerStatefulWidget {
  const AvatarEditorScreen({super.key});

  @override
  ConsumerState<AvatarEditorScreen> createState() => _AvatarEditorScreenState();
}

class _AvatarEditorScreenState extends ConsumerState<AvatarEditorScreen> {
  _Tab _tab = _Tab.body;

  /// Cambios sin confirmar; `null` mientras no se haya tocado nada.
  AvatarStyle? _draft;
  bool _saving = false;

  AvatarStyle get _saved =>
      ref.read(avatarStyleProvider).value ?? const AvatarStyle();

  bool get _dirty => _draft != null && _draft != _saved;

  void _update(AvatarStyle Function(AvatarStyle) apply) =>
      setState(() => _draft = apply(_draft ?? _saved));

  Future<void> _confirm() async {
    final draft = _draft;
    setState(() => _saving = true);
    if (draft != null) {
      await ref.read(avatarStyleProvider.notifier).save(draft);
    }
    if (!mounted) return;
    _draft = null;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Avatar guardado')));
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Descartar los cambios?'),
        content: const Text(
          'Tu avatar volverá a como estaba. Toca «Confirmar» si quieres '
          'guardarlo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Seguir editando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) return;
    setState(() => _draft = null);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(avatarStyleProvider).value ?? const AvatarStyle();
    final style = _draft ?? saved;
    final garments = _previewOutfit();

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tu avatar'),
          actions: [
            TextButton.icon(
              onPressed: _dirty ? () => setState(() => _draft = null) : null,
              icon: const Icon(Icons.undo),
              label: const Text('Restablecer'),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: FilledButton.icon(
              onPressed: _saving ? null : _confirm,
              icon: const Icon(Icons.check),
              label: const Text('Confirmar'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: AnnieSurface(
                  gradient: AppGradients.soft(context),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Stack(
                    children: [
                      Center(
                        // Tocar el avatar lo abre en grande.
                        child: GestureDetector(
                          onTap: () => _openZoom(style, garments),
                          child: SizedBox(
                            // En pantallas bajas el avatar se achica para
                            // dejar lugar a las opciones.
                            height: (MediaQuery.sizeOf(context).height * 0.28)
                                .clamp(140.0, 230.0),
                            child: AvatarView(
                              garments: garments,
                              style: style,
                              pose: style.homePose,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: AppSpacing.sm,
                        bottom: 0,
                        child: IconButton.filledTonal(
                          tooltip: 'Ver en grande',
                          onPressed: () => _openZoom(style, garments),
                          icon: const Icon(Icons.zoom_in),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.regular,
                ),
                child: AnniePillTabs<_Tab>(
                  tabs: const [
                    (
                      value: _Tab.body,
                      label: 'Cuerpo',
                      icon: Icons.accessibility_new,
                      count: null,
                    ),
                    (
                      value: _Tab.face,
                      label: 'Cara',
                      icon: Icons.face_outlined,
                      count: null,
                    ),
                    (
                      value: _Tab.hair,
                      label: 'Pelo',
                      icon: Icons.face_retouching_natural,
                      count: null,
                    ),
                    (
                      value: _Tab.pose,
                      label: 'Pose',
                      icon: Icons.waving_hand_outlined,
                      count: null,
                    ),
                  ],
                  selected: _tab,
                  onSelected: (tab) => setState(() => _tab = tab),
                ),
              ),
              Expanded(
                // Las opciones se desplazan también arrastrando con el mouse
                // o el trackpad (en web, por defecto solo con la rueda).
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                  child: Scrollbar(
                    child: ListView(
                      key: PageStorageKey(_tab),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        AppSpacing.xxl,
                      ),
                      children: switch (_tab) {
                        _Tab.body => _bodyOptions(style),
                        _Tab.face => _faceOptions(style, garments),
                        _Tab.hair => _hairOptions(style),
                        _Tab.pose => _poseOptions(style, garments),
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _bodyOptions(AvatarStyle style) => [
    _GenderPicker(
      selected: style.gender,
      onSelected: (g) => _update((s) => s.withGender(g)),
    ),
    _Section(
      icon: Icons.height,
      title: 'Estatura',
      subtitle: style.height.label,
      child: _Chips<BodyHeight>(
        values: BodyHeight.values,
        label: (v) => v.label,
        selected: style.height,
        onSelected: (v) => _update((s) => s.copyWith(height: v)),
      ),
    ),
    _Section(
      icon: Icons.accessibility,
      title: 'Contextura',
      subtitle: style.build.label,
      child: _Chips<BodyBuild>(
        values: BodyBuild.values,
        label: (v) => v.label,
        selected: style.build,
        onSelected: (v) => _update((s) => s.copyWith(build: v)),
      ),
    ),
    _Section(
      icon: Icons.tune,
      title: 'Proporciones',
      subtitle: style.proportions.isNeutral ? 'Normales' : 'Ajustadas',
      child: _ProportionSliders(
        proportions: style.proportions,
        isFemale: style.gender == AvatarGender.female,
        onChanged: (slider, value) => _update(
          (s) =>
              s.copyWith(proportions: s.proportions.withValue(slider, value)),
        ),
        onReset: () =>
            _update((s) => s.copyWith(proportions: const BodyProportions())),
      ),
    ),
    _Section(
      icon: Icons.palette_outlined,
      title: 'Tono de piel',
      subtitle: style.skin.label,
      child: _ColorRow<SkinTone>(
        values: SkinTone.values,
        color: (v) => v.base,
        label: (v) => v.label,
        selected: style.skin,
        onSelected: (v) => _update((s) => s.copyWith(skin: v)),
      ),
    ),
  ];

  List<Widget> _faceOptions(AvatarStyle style, List<Garment> garments) => [
    _Section(
      icon: Icons.zoom_in,
      title: 'Detalles del rostro',
      subtitle: 'Vista ampliada',
      child: OutlinedButton.icon(
        onPressed: () => _openZoom(style, garments, startOnFace: true),
        icon: const Icon(Icons.face_retouching_natural),
        label: const Text('Ampliar rostro'),
      ),
    ),
    _Section(
      icon: Icons.face_outlined,
      title: 'Forma de cara',
      subtitle: style.faceShape.label,
      child: _BustGrid<FaceShape>(
        values: FaceShape.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(faceShape: v),
        selected: style.faceShape,
        onSelected: (v) => _update((s) => s.copyWith(faceShape: v)),
      ),
    ),
    _Section(
      icon: Icons.blur_on,
      title: 'Pecas y lunares',
      subtitle: style.marks.label,
      child: _BustGrid<SkinMarks>(
        values: SkinMarks.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(marks: v),
        selected: style.marks,
        onSelected: (v) => _update((s) => s.copyWith(marks: v)),
      ),
    ),
    _Section(
      icon: Icons.visibility_outlined,
      title: 'Ojos',
      subtitle: style.eyeShape.label,
      child: _BustGrid<EyeShape>(
        values: EyeShape.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(eyeShape: v),
        selected: style.eyeShape,
        onSelected: (v) => _update((s) => s.copyWith(eyeShape: v)),
      ),
    ),
    _Section(
      icon: Icons.color_lens_outlined,
      title: 'Color de ojos',
      subtitle: style.eyeColor.label,
      child: _ColorRow<EyeColor>(
        values: EyeColor.values,
        color: (v) => v.color,
        label: (v) => v.label,
        selected: style.eyeColor,
        onSelected: (v) => _update((s) => s.copyWith(eyeColor: v)),
      ),
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Pestañas marcadas'),
      value: style.lashes,
      onChanged: (v) => _update((s) => s.copyWith(lashes: v)),
    ),
    const SizedBox(height: AppSpacing.md),
    _Section(
      icon: Icons.remove,
      title: 'Cejas',
      subtitle: style.eyebrows.label,
      child: _BustGrid<Eyebrows>(
        values: Eyebrows.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(eyebrows: v),
        selected: style.eyebrows,
        onSelected: (v) => _update((s) => s.copyWith(eyebrows: v)),
      ),
    ),
    _Section(
      icon: Icons.face_outlined,
      title: 'Nariz',
      subtitle: style.nose.label,
      child: _BustGrid<NoseShape>(
        values: NoseShape.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(nose: v),
        selected: style.nose,
        onSelected: (v) => _update((s) => s.copyWith(nose: v)),
      ),
    ),
    _Section(
      icon: Icons.sentiment_satisfied_alt_outlined,
      title: 'Boca',
      subtitle: style.mouth.label,
      child: _BustGrid<MouthShape>(
        values: MouthShape.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(mouth: v),
        selected: style.mouth,
        onSelected: (v) => _update((s) => s.copyWith(mouth: v)),
      ),
    ),
    _Section(
      icon: Icons.brush_outlined,
      title: 'Color de labios',
      subtitle: style.lips.label,
      child: _ColorRow<LipColor>(
        values: LipColor.values,
        color: (v) =>
            v.color ??
            Color.lerp(style.skin.shadow, const Color(0xFFA54848), 0.4)!,
        label: (v) => v.label,
        selected: style.lips,
        onSelected: (v) => _update((s) => s.copyWith(lips: v)),
      ),
    ),
    // El avatar de mujer no lleva barba ni bigote.
    if (style.allowsFacialHair)
      _Section(
        icon: Icons.face_6_outlined,
        title: 'Barba y bigote',
        subtitle: style.facialHair.label,
        child: _BustGrid<FacialHair>(
          values: FacialHair.values,
          label: (v) => v.label,
          preview: (v) => style.copyWith(facialHair: v),
          selected: style.facialHair,
          onSelected: (v) => _update((s) => s.copyWith(facialHair: v)),
        ),
      ),
    _Section(
      icon: Icons.visibility,
      title: 'Lentes',
      subtitle: style.glasses.label,
      child: _BustGrid<Glasses>(
        values: Glasses.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(glasses: v),
        selected: style.glasses,
        onSelected: (v) => _update((s) => s.copyWith(glasses: v)),
      ),
    ),
  ];

  List<Widget> _hairOptions(AvatarStyle style) => [
    _Section(
      icon: Icons.face_retouching_natural,
      title: 'Peinado',
      subtitle: style.hairStyle.label,
      child: _BustGrid<HairStyle>(
        values: HairStyle.values,
        label: (v) => v.label,
        preview: (v) => style.copyWith(hairStyle: v),
        selected: style.hairStyle,
        onSelected: (v) => _update((s) => s.copyWith(hairStyle: v)),
      ),
    ),
    _Section(
      icon: Icons.brush_outlined,
      title: style.hairStyle.isCovering ? 'Color de la tela' : 'Color de pelo',
      subtitle: style.hairColor.label,
      child: _ColorRow<HairColor>(
        values: HairColor.values,
        color: (v) => v.color,
        label: (v) => v.label,
        selected: style.hairColor,
        onSelected: (v) => _update((s) => s.copyWith(hairColor: v)),
      ),
    ),
  ];

  List<Widget> _poseOptions(AvatarStyle style, List<Garment> garments) {
    final look = AvatarLook.fromGarments(garments);
    return [
      _Section(
        icon: Icons.waving_hand_outlined,
        title: 'Pose en el inicio',
        subtitle: style.homePose.label,
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: 0.62,
          children: [
            for (final pose in AvatarPose.values)
              _OptionTile(
                label: pose.label,
                selected: style.homePose == pose,
                onTap: () => _update((s) => s.copyWith(homePose: pose)),
                child: AvatarFigure(look: look, style: style, pose: pose),
              ),
          ],
        ),
      ),
    ];
  }

  void _openZoom(
    AvatarStyle style,
    List<Garment> garments, {
    bool startOnFace = false,
  }) => showAvatarZoom(
    context,
    style: style,
    look: AvatarLook.fromGarments(garments),
    pose: style.homePose,
    startOnFace: startOnFace,
  );

  /// Un outfit para la vista previa: el primero que tenga el usuario.
  List<Garment> _previewOutfit() {
    final outfits = ref.watch(outfitsProvider).value ?? const [];
    final garments = ref.watch(garmentsProvider).value ?? const <Garment>[];
    if (outfits.isEmpty) return const [];
    final ids = outfits.first.garmentIds;
    return [for (final id in ids) ...garments.where((g) => g.id == id)];
  }
}

/// Elección de género. Mientras no se haya elegido, se destaca.
class _GenderPicker extends StatelessWidget {
  const _GenderPicker({required this.selected, required this.onSelected});

  final AvatarGender? selected;
  final ValueChanged<AvatarGender> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final missing = selected == null;
    final picker = _Section(
      icon: Icons.wc,
      title: 'Género',
      subtitle: selected?.label ?? 'Sin elegir',
      child: _Chips<AvatarGender>(
        values: AvatarGender.values,
        label: (v) => v.label,
        selected: selected,
        onSelected: onSelected,
      ),
    );
    if (!missing) return picker;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '¿Con qué género te identificas?',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Así la silueta del avatar se parece a la tuya y ves cómo te '
            'queda la ropa. Después puedes cambiar todo lo demás.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.regular),
          _Chips<AvatarGender>(
            values: AvatarGender.values,
            label: (v) => v.label,
            selected: null,
            onSelected: onSelected,
          ),
        ],
      ),
    );
  }
}

/// Deslizadores del cuerpo, al estilo de los editores de personajes: cada
/// parte se agranda o achica a partir de la forma base.
class _ProportionSliders extends StatelessWidget {
  const _ProportionSliders({
    required this.proportions,
    required this.isFemale,
    required this.onChanged,
    required this.onReset,
  });

  final BodyProportions proportions;
  final bool isFemale;
  final void Function(BodySlider slider, double value) onChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String sliderLabel(BodySlider slider) =>
        isFemale && slider == BodySlider.bust ? 'Busto' : slider.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final slider in BodySlider.values) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  sliderLabel(slider),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Text(_valueLabel(proportions[slider]), style: muted),
            ],
          ),
          if (isFemale && slider == BodySlider.bust)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Ajusta el volumen del busto bajo la ropa.',
                style: muted,
              ),
            ),
          Slider(
            value: proportions[slider],
            min: -1,
            max: 1,
            divisions: 20,
            label: _valueLabel(proportions[slider]),
            semanticFormatterCallback: (v) =>
                '${sliderLabel(slider)} ${_valueLabel(v)}',
            onChanged: (v) => onChanged(slider, v),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(slider.minLabel, style: muted),
                Text(slider.maxLabel, style: muted),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: proportions.isNeutral ? null : onReset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Proporciones normales'),
          ),
        ),
      ],
    );
  }

  static String _valueLabel(double v) {
    final n = (v * 100).round();
    if (n == 0) return 'Normal';
    return n > 0 ? '+$n' : '−${-n}';
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnnieIconBubble(icon: icon, size: 32, iconSize: 17),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.regular),
          child,
        ],
      ),
    );
  }
}

class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.values,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final List<T> values;
  final String Function(T) label;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      for (final value in values)
        ChoiceChip(
          label: Text(label(value)),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}

class _ColorRow<T> extends StatelessWidget {
  const _ColorRow({
    required this.values,
    required this.color,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final List<T> values;
  final Color Function(T) color;
  final String Function(T) label;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      for (final value in values)
        _ColorDot(
          color: color(value),
          label: label(value),
          selected: value == selected,
          onTap: () => onSelected(value),
        ),
    ],
  );
}

/// Cuadrícula de opciones con la cabeza del avatar como vista previa.
class _BustGrid<T> extends StatelessWidget {
  const _BustGrid({
    required this.values,
    required this.label,
    required this.preview,
    required this.selected,
    required this.onSelected,
  });

  final List<T> values;
  final String Function(T) label;
  final AvatarStyle Function(T) preview;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 4,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: AppSpacing.sm,
    crossAxisSpacing: AppSpacing.sm,
    childAspectRatio: 0.82,
    children: [
      for (final value in values)
        _OptionTile(
          label: label(value),
          selected: value == selected,
          onTap: () => onSelected(value),
          child: AvatarBust(style: preview(value)),
        ),
    ],
  );
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerLowest,
        elevation: selected ? 0 : 1,
        shadowColor: scheme.shadow.withValues(alpha: 0.25),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 0.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              children: [
                Expanded(child: child),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2.5 : 1,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: selected
                  ? Icon(
                      Icons.check,
                      size: 20,
                      color: color.computeLuminance() > 0.5
                          ? Colors.black87
                          : Colors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
