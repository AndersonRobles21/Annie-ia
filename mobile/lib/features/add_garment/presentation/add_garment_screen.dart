import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/data/ids.dart';
import '../../../core/photos/photo_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../wardrobe/domain/garment.dart';
import '../../weather/weather_providers.dart';
import '../data/garment_analysis_service.dart';
import '../data/photo_capture_service.dart';
import 'photo_guide.dart';

/// Alta de una prenda o, con [garmentId], edición de una existente.
class AddGarmentScreen extends ConsumerStatefulWidget {
  const AddGarmentScreen({super.key, this.garmentId});

  final String? garmentId;

  @override
  ConsumerState<AddGarmentScreen> createState() => _AddGarmentScreenState();
}

class _AddGarmentScreenState extends ConsumerState<AddGarmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  final _photoService = PhotoCaptureService();
  final Set<Season> _seasons = {Season.spring, Season.summer};
  final Set<Occasion> _occasions = {Occasion.casual};
  GarmentCategory _category = GarmentCategory.tops;
  GarmentType _type = GarmentType.tshirt;

  /// Colores en orden de elección; el primero es el principal.
  final List<GarmentColor> _colors = [GarmentColor.white];
  static const _maxColors = 3;

  /// Temporadas sugeridas por el clima de hoy (solo al agregar).
  bool _seasonsFromWeather = false;

  /// Foto recién tomada o elegida (aún sin guardar).
  CapturedPhoto? _newPhoto;
  Uint8List? _newPhotoPreview;

  /// Prenda que se está editando; `null` al agregar.
  Garment? _editing;
  bool _missing = false;
  bool _pickingPhoto = false;
  bool _saving = false;
  String? _photoError;

  /// Análisis con IA de la foto nueva. Al agregar se aplica solo; al editar,
  /// el usuario decide si usarlo.
  GarmentAnalysis? _analysis;
  bool _analyzing = false;
  bool _analysisApplied = false;
  String? _analysisError;

  /// Identifica la petición vigente: si llega otra foto, la respuesta de la
  /// anterior se descarta.
  int _analysisRequest = 0;

  bool get _isEditing => widget.garmentId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.garmentId;
    if (id == null) {
      // Prenda nueva: temporada según el clima de hoy, si se conoce.
      final weather = ref.read(todayForecastProvider).value?.kind;
      if (weather != null) {
        _seasons
          ..clear()
          ..addAll(weather.seasons);
        _seasonsFromWeather = true;
      }
      return;
    }
    final garments = ref.read(garmentsProvider).value ?? const <Garment>[];
    final matches = garments.where((g) => g.id == id);
    if (matches.isEmpty) {
      _missing = true;
      return;
    }
    final garment = _editing = matches.first;
    _nameController.text = garment.name;
    _notesController.text = garment.notes;
    _category = garment.category;
    _type = garment.type;
    _colors
      ..clear()
      ..addAll(garment.colors.take(_maxColors));
    _seasons
      ..clear()
      ..addAll(garment.seasons);
    _occasions
      ..clear()
      ..addAll(garment.occasions);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_missing) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editar prenda')),
        body: const AnnieEmptyState(
          icon: Icons.checkroom_outlined,
          title: 'Prenda no encontrada',
          message: 'Puede que ya no esté en tu armario.',
        ),
      );
    }
    return _form(context);
  }

  Widget _form(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_isEditing ? 'Editar prenda' : 'Agregar prenda'),
      actions: [
        TextButton(
          onPressed: _saving || _pickingPhoto ? null : _cancel,
          child: const Text('Cancelar'),
        ),
      ],
    ),
    body: Form(
      key: _formKey,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                _photoSection(context),
                ..._analysisSection(context),
                const SizedBox(height: AppSpacing.xl),
                TextFormField(
                  controller: _nameController,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la prenda',
                    hintText: 'Ej. Camisa de lino',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().length < 2) {
                      return 'Escribe al menos 2 caracteres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                _dropdown<GarmentCategory>(
                  label: 'Categoría',
                  value: _category,
                  items: GarmentCategory.values,
                  labelFor: (category) => category.label,
                  onChanged: (category) {
                    if (category == null) return;
                    setState(() {
                      _category = category;
                      _type = GarmentType.forCategory(category).first;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                _dropdown<GarmentType>(
                  label: 'Tipo de prenda',
                  value: _type,
                  items: GarmentType.forCategory(_category),
                  labelFor: (type) => type.label,
                  onChanged: (type) {
                    if (type != null) setState(() => _type = type);
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Colores', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Toca hasta $_maxColors; el primero es el principal.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final color in GarmentColor.values)
                      _colorSwatch(context, color),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _colors.length == 1
                      ? _colors.first.label
                      : 'Principal: ${_colors.first.label} · también '
                            '${_colors.skip(1).map((c) => c.label.toLowerCase()).join(' y ')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Temporada',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (_seasonsFromWeather) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Marcamos las que encajan con el clima de hoy; ajústalas si quieres.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final season in Season.values)
                      AnnieChoiceChip(
                        label: season.label,
                        selected: _seasons.contains(season),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _seasons.add(season);
                          } else {
                            _seasons.remove(season);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Ocasiones',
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
                        selected: _occasions.contains(occasion),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _occasions.add(occasion);
                          } else {
                            _occasions.remove(occasion);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _notesController,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 240,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    hintText: 'Material, cuidado o detalles',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const AnnieNotice(
                  icon: Icons.phone_android_outlined,
                  message: 'Los datos y la foto se guardan en este dispositivo. Si desinstalas la app, se borrarán.',
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: _saving || _pickingPhoto ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _isEditing ? 'Guardar cambios' : 'Guardar prenda',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _photoSection(BuildContext context) {
    final photo = _newPhotoPreview;
    final existing = _editing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (photo == null && existing != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: SizedBox(
              height: 300,
              child: GarmentMedia(
                garment: existing,
                square: true,
                fullSize: true,
              ),
            ),
          )
        else if (photo == null)
          Container(
            height: 240,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  size: 44,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Agrega una foto de tu prenda',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Toma una foto o elige una de tu galería',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: SizedBox(
              height: 300,
              child: Image.memory(
                photo,
                fit: BoxFit.cover,
                semanticLabel: 'Vista previa de la fotografía de la prenda',
                errorBuilder: (context, error, stackTrace) => const AnnieNotice(
                  message: 'No se pudo mostrar la imagen seleccionada.',
                  icon: Icons.broken_image_outlined,
                ),
              ),
            ),
          ),
        if (_photoError != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _photoError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickingPhoto ? null : _capture,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Cámara'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _pickingPhoto ? null : _pick,
                icon: _pickingPhoto
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.photo_library_outlined),
                label: const Text('Galería'),
              ),
            ),
          ],
        ),
        if (_newPhotoPreview == null && _editing == null) ...[
          const SizedBox(height: AppSpacing.sm),
          const AnnieNotice(
            icon: Icons.lightbulb_outline,
            message: 'Para una buena foto: luz natural, fondo liso y la prenda completa y extendida dentro del encuadre. Zapatos: el par junto, de lado.',
          ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => showPhotoGuide(context),
            icon: const Icon(Icons.help_outline),
            label: const Text('¿Cómo tomar la foto?'),
          ),
        ),
      ],
    );
  }

  /// Estado del análisis con IA bajo la foto (vacío si no hay foto nueva).
  List<Widget> _analysisSection(BuildContext context) {
    if (_newPhoto == null) return const [];
    final theme = Theme.of(context);
    final analysis = _analysis;
    final error = _analysisError;
    final children = <Widget>[];
    if (_analyzing) {
      children.add(
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Analizando la prenda… puedes seguir completando los datos.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (error != null) {
      children.addAll([
        AnnieNotice(icon: Icons.cloud_off_outlined, message: error),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _saving ? null : () => _analyze(_newPhoto!),
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar análisis'),
          ),
        ),
      ]);
    } else if (analysis != null) {
      if (analysis.isEmpty) {
        children.add(
          const AnnieNotice(
            icon: Icons.help_outline,
            message: 'No reconocimos una prenda en la foto. Completa los datos a mano.',
          ),
        );
      } else if (_analysisApplied) {
        children.add(
          const AnnieNotice(
            icon: Icons.auto_awesome_outlined,
            message: 'Completamos los datos a partir de la foto. Revísalos antes de guardar.',
          ),
        );
      } else {
        children.addAll([
          const AnnieNotice(
            icon: Icons.auto_awesome_outlined,
            message: 'Tenemos sugerencias para esta foto.',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _applyAnalysis(analysis),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Usar sugerencias'),
            ),
          ),
        ]);
      }
      for (final warning in analysis.qualityWarnings) {
        children.addAll([
          const SizedBox(height: AppSpacing.sm),
          AnnieNotice(icon: Icons.photo_camera_outlined, message: warning),
        ]);
      }
    }
    if (children.isEmpty) return const [];
    return [const SizedBox(height: AppSpacing.md), ...children];
  }

  Future<void> _analyze(CapturedPhoto photo) async {
    final request = ++_analysisRequest;
    setState(() {
      _analyzing = true;
      _analysis = null;
      _analysisError = null;
      _analysisApplied = false;
    });
    try {
      final analysis = await ref
          .read(garmentAnalysisServiceProvider)
          .analyze(photo.display);
      if (!mounted || request != _analysisRequest) return;
      setState(() => _analysis = analysis);
      // Al agregar, las sugerencias se aplican directamente.
      if (!_isEditing && !analysis.isEmpty) _applyAnalysis(analysis);
    } on GarmentAnalysisException catch (error) {
      if (!mounted || request != _analysisRequest) return;
      setState(() => _analysisError = error.message);
    } catch (_) {
      if (!mounted || request != _analysisRequest) return;
      setState(() => _analysisError = 'El análisis falló. Inténtalo de nuevo.');
    } finally {
      if (mounted && request == _analysisRequest) {
        setState(() => _analyzing = false);
      }
    }
  }

  /// Rellena el formulario con las sugerencias. Respeta el nombre que el
  /// usuario ya haya escrito.
  void _applyAnalysis(GarmentAnalysis analysis) {
    setState(() {
      final name = analysis.name;
      if (name != null && _nameController.text.trim().isEmpty) {
        _nameController.text = name.length > 60 ? name.substring(0, 60) : name;
      }
      final type = analysis.type;
      final category = analysis.category;
      if (type != null) {
        _category = type.category;
        _type = type;
      } else if (category != null && category != _category) {
        _category = category;
        _type = GarmentType.forCategory(category).first;
      }
      if (analysis.colors.isNotEmpty) {
        _colors
          ..clear()
          ..addAll(analysis.colors.take(_maxColors));
      }
      if (analysis.seasons.isNotEmpty) {
        _seasons
          ..clear()
          ..addAll(analysis.seasons);
        _seasonsFromWeather = false;
      }
      if (analysis.occasions.isNotEmpty) {
        _occasions
          ..clear()
          ..addAll(analysis.occasions);
      }
      _analysisApplied = true;
    });
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) labelFor,
    required ValueChanged<T?> onChanged,
  }) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        items: [
          for (final item in items)
            DropdownMenuItem<T>(value: item, child: Text(labelFor(item))),
        ],
        onChanged: onChanged,
      ),
    ),
  );

  /// Círculo de color: tocar agrega o quita; muestra el orden (1 = principal).
  Widget _colorSwatch(BuildContext context, GarmentColor color) {
    final scheme = Theme.of(context).colorScheme;
    final index = _colors.indexOf(color);
    final selected = index != -1;
    return Semantics(
      button: true,
      selected: selected,
      label: selected
          ? '${color.label}, ${index == 0 ? 'color principal' : 'color ${index + 1}'}'
          : color.label,
      excludeSemantics: true,
      child: Tooltip(
        message: color.label,
        child: InkWell(
          onTap: () => _toggleColor(color),
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color.value,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black12),
              ),
              child: selected
                  ? Center(
                      child: Text(
                        '${index + 1}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: color.isLight ? AppColors.ink : Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  void _toggleColor(GarmentColor color) {
    if (_colors.contains(color)) {
      if (_colors.length == 1) return; // Siempre al menos un color.
      setState(() => _colors.remove(color));
      return;
    }
    if (_colors.length >= _maxColors) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Máximo $_maxColors colores: quita uno para cambiarlo.',
            ),
          ),
        );
      return;
    }
    setState(() => _colors.add(color));
  }

  Future<void> _pick() => _usePhoto(_photoService.pickFromGallery);

  Future<void> _capture() => _usePhoto(_photoService.captureWithCamera);

  Future<void> _usePhoto(Future<CapturedPhoto?> Function() getPhoto) async {
    // La primera vez se explica cómo tomar una buena foto.
    try {
      await showPhotoGuideOnce(context, ref);
    } catch (_) {
      // Si no se puede leer el ajuste, se sigue sin la guía.
    }
    if (!mounted) return;
    setState(() {
      _pickingPhoto = true;
      _photoError = null;
    });
    try {
      final photo = await getPhoto();
      if (!mounted || photo == null) return;
      setState(() {
        _newPhoto = photo;
        _newPhotoPreview = Uint8List.fromList(photo.display);
        _photoError = null;
      });
      unawaited(_analyze(photo));
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(
        () => _photoError = error.message ?? 'No se pudo obtener la foto.',
      );
    } on MissingPluginException {
      if (!mounted) return;
      setState(
        () => _photoError =
            'La cámara y galería están disponibles en Android en este MVP.',
      );
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final photo = _newPhoto;
    final editing = _editing;
    if (photo == null && editing == null) {
      setState(() => _photoError = 'Agrega una fotografía para continuar.');
      return;
    }
    if (_seasons.isEmpty || _occasions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona al menos una temporada y una ocasión.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final controller = ref.read(garmentsProvider.notifier);
    try {
      if (editing != null) {
        await controller.edit(
          editing.copyWith(
            name: _nameController.text.trim(),
            category: _category,
            type: _type,
            // El formulario elige el color principal; se conservan los demás.
            colors: List.of(_colors),
            seasons: Set.of(_seasons),
            occasions: Set.of(_occasions),
            notes: _notesController.text.trim(),
          ),
          newPhoto: photo,
        );
        if (!mounted) return;
        Navigator.of(context).pop();
        return;
      }
      final garment = Garment(
        id: newId(),
        name: _nameController.text.trim(),
        category: _category,
        type: _type,
        colors: List.of(_colors),
        seasons: Set.of(_seasons),
        occasions: Set.of(_occasions),
        createdAt: DateTime.now(),
        notes: _notesController.text.trim(),
      );
      await controller.add(garment, photo: photo);
      if (!mounted) return;
      Navigator.of(context)
          .pushReplacementNamed(AppRoutes.garmentDetail, arguments: garment.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar la prenda: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _cancel() async {
    final hasChanges =
        _newPhoto != null ||
        _nameController.text.trim() != (_editing?.name ?? '');
    if (hasChanges) {
      final shouldDiscard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Descartar cambios?'),
          content: const Text('La información de esta prenda no se guardará.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Seguir editando'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Descartar'),
            ),
          ],
        ),
      );
      if (shouldDiscard != true || !mounted) return;
    }
    Navigator.of(context).pop();
  }
}
