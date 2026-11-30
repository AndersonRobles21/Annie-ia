import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../app/router.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../../../core/widgets/garment_widgets.dart';
import '../../wardrobe/domain/garment.dart';
import '../data/photo_capture_service.dart';

class AddGarmentScreen extends ConsumerStatefulWidget {
  const AddGarmentScreen({super.key});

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
  GarmentColor _color = GarmentColor.white;
  Uint8List? _photoBytes;
  bool _pickingPhoto = false;
  bool _saving = false;
  String? _photoError;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Agregar prenda'),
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
                Text('Color principal', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final color in GarmentColor.values)
                      Semantics(
                        button: true,
                        selected: _color == color,
                        label: color.label,
                        child: Tooltip(
                          message: color.label,
                          child: InkWell(
                            onTap: () => setState(() => _color = color),
                            customBorder: const CircleBorder(),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 40,
                              height: 40,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _color == color
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.outlineVariant,
                                  width: _color == color ? 2 : 1,
                                ),
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: color.value,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black12),
                                ),
                                child: _color == color
                                    ? Icon(
                                        Icons.check,
                                        size: 18,
                                        color: color.isLight
                                            ? AppColors.ink
                                            : Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _color.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Temporada', style: Theme.of(context).textTheme.titleSmall),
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
                Text('Ocasiones', style: Theme.of(context).textTheme.titleSmall),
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
                  message:
                      'Los datos y la foto se guardan solo en memoria durante esta sesión. El guardado persistente se implementará con el backend.',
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
                  label: const Text('Guardar prenda'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _photoSection(BuildContext context) {
    final photo = _photoBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (photo == null)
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
      ],
    );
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

  Future<void> _pick() => _usePhoto(_photoService.pickFromGallery);

  Future<void> _capture() => _usePhoto(_photoService.captureWithCamera);

  Future<void> _usePhoto(Future<Uint8List?> Function() getPhoto) async {
    setState(() {
      _pickingPhoto = true;
      _photoError = null;
    });
    try {
      final bytes = await getPhoto();
      if (!mounted || bytes == null) return;
      setState(() {
        _photoBytes = bytes;
        _photoError = null;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _photoError = error.message ?? 'No se pudo obtener la foto.');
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
    final photo = _photoBytes;
    if (photo == null) {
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
    final garment = Garment(
      id: 'g${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      category: _category,
      type: _type,
      colors: [_color],
      seasons: Set.of(_seasons),
      occasions: Set.of(_occasions),
      createdAt: DateTime.now(),
      notes: _notesController.text.trim(),
      photoBytes: photo,
    );
    try {
      await ref.read(garmentsProvider.notifier).add(garment);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.garmentDetail,
        arguments: garment.id,
      );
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
    final hasChanges = _photoBytes != null || _nameController.text.isNotEmpty;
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
