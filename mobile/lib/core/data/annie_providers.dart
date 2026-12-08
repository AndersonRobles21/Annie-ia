import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/account_providers.dart';
import '../../features/outfits/domain/outfit.dart';
import '../../features/outfits/domain/outfit_calendar.dart';
import '../../features/profile/domain/annie_profile.dart';
import '../../features/recommendations/domain/outfit_feedback.dart';
import '../../features/wardrobe/domain/garment.dart';
import '../photos/photo_store.dart';
import 'annie_catalog.dart';
import 'annie_repository.dart';

/// Repositorio de datos. `main.dart` lo reemplaza por el de SQLite; las
/// pruebas, por uno en memoria.
final annieRepositoryProvider = Provider<AnnieRepository>(
  (ref) => throw UnimplementedError(
    'annieRepositoryProvider debe configurarse en ProviderScope.overrides.',
  ),
);

/// Almacenamiento de fotos. Se configura igual que el repositorio.
final photoStoreProvider = Provider<PhotoStore>(
  (ref) => throw UnimplementedError(
    'photoStoreProvider debe configurarse en ProviderScope.overrides.',
  ),
);

/// Cambia los datos locales a los de la cuenta indicada (`null` = sin
/// sesión) antes de usarlos. `main.dart` lo conecta con `local_space.dart`;
/// en pruebas no hace nada.
final localSpaceSwitcherProvider =
    Provider<Future<void> Function(String? userId)>((ref) => (_) async {});

/// Cuenta dueña de los datos locales en uso. `main.dart` lo configura; en
/// pruebas es `null` y no se comprueba.
final localSpaceOwnerProvider = Provider<({String? userId})?>((ref) => null);

/// Tema guardado, leído antes de arrancar la app para evitar un parpadeo.
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

const themeModeSettingKey = 'theme_mode';

// ------------------------------------------------------------------ prendas

final garmentsProvider =
    AsyncNotifierProvider<GarmentsController, List<Garment>>(
      GarmentsController.new,
    );

class GarmentsController extends AsyncNotifier<List<Garment>> {
  AnnieRepository get _repository => ref.read(annieRepositoryProvider);
  PhotoStore get _photos => ref.read(photoStoreProvider);

  @override
  Future<List<Garment>> build() =>
      ref.watch(annieRepositoryProvider).getGarments();

  /// Guarda una prenda nueva. Primero escribe la foto y luego la fila; si la
  /// base falla, borra la foto para no dejar archivos huérfanos.
  Future<Garment> add(Garment garment, {CapturedPhoto? photo}) async {
    final savedPhoto = photo == null
        ? null
        : await _photos.save(garment.id, photo);
    try {
      final saved = await _repository.saveGarment(
        garment.copyWith(photo: savedPhoto),
      );
      _replace(saved);
      return saved;
    } catch (_) {
      if (savedPhoto != null) await _photos.delete(savedPhoto);
      rethrow;
    }
  }

  /// Actualiza una prenda. Si hay foto nueva, la anterior solo se borra
  /// después de que la base confirme el cambio.
  Future<Garment> edit(Garment garment, {CapturedPhoto? newPhoto}) async {
    final previous = _find(garment.id)?.photo;
    final savedPhoto = newPhoto == null
        ? null
        : await _photos.save(garment.id, newPhoto);
    try {
      final saved = await _repository.saveGarment(
        savedPhoto == null ? garment : garment.copyWith(photo: savedPhoto),
      );
      if (savedPhoto != null && previous != null) {
        await _photos.delete(previous);
      }
      _replace(saved);
      return saved;
    } catch (_) {
      if (savedPhoto != null) await _photos.delete(savedPhoto);
      rethrow;
    }
  }

  Future<void> toggleFavorite(Garment garment) async => _replace(
    await _repository.setGarmentFavorite(garment.id, !garment.favorite),
  );

  Future<void> setStatus(Garment garment, GarmentStatus status) async =>
      _replace(await _repository.setGarmentStatus(garment.id, status));

  /// Elimina la prenda, sus fotos y su presencia en outfits.
  Future<void> delete(Garment garment) async {
    final photo = await _repository.deleteGarment(garment.id);
    if (photo != null) await _photos.delete(photo);
    state = AsyncData([
      for (final item in state.value ?? const <Garment>[])
        if (item.id != garment.id) item,
    ]);
    ref
      ..invalidate(outfitsProvider)
      ..invalidate(wearsProvider)
      ..invalidate(plansProvider);
  }

  /// Quita las prendas y outfits de ejemplo para empezar el armario propio.
  Future<void> clearDemoData() async {
    final photos = await _repository.clearDemoData();
    for (final photo in photos) {
      await _photos.delete(photo);
    }
    ref
      ..invalidateSelf()
      ..invalidate(outfitsProvider)
      ..invalidate(wearsProvider)
      ..invalidate(plansProvider);
    await future;
  }

  Garment? _find(String id) {
    for (final item in state.value ?? const <Garment>[]) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _replace(Garment updated) {
    final current = state.value ?? const <Garment>[];
    final exists = current.any((item) => item.id == updated.id);
    state = AsyncData([
      for (final item in current)
        if (item.id == updated.id) updated else item,
      if (!exists) updated,
    ]);
  }
}

// ------------------------------------------------------------------ outfits

final outfitsProvider = AsyncNotifierProvider<OutfitsController, List<Outfit>>(
  OutfitsController.new,
);

class OutfitsController extends AsyncNotifier<List<Outfit>> {
  AnnieRepository get _repository => ref.read(annieRepositoryProvider);

  @override
  Future<List<Outfit>> build() =>
      ref.watch(annieRepositoryProvider).getOutfits();

  Future<Outfit> save(Outfit outfit) async {
    final saved = await _repository.saveOutfit(outfit);
    _replace(saved);
    return saved;
  }

  Future<void> toggleFavorite(Outfit outfit) async => _replace(
    await _repository.setOutfitFavorite(outfit.id, !outfit.favorite),
  );

  Future<void> rate(Outfit outfit, int rating) async => _replace(
    await _repository.rateOutfit(
      outfit.id,
      outfit.rating == rating ? 0 : rating,
    ),
  );

  Future<void> delete(Outfit outfit) async {
    await _repository.deleteOutfit(outfit.id);
    state = AsyncData([
      for (final item in state.value ?? const <Outfit>[])
        if (item.id != outfit.id) item,
    ]);
    ref
      ..invalidate(wearsProvider)
      ..invalidate(plansProvider);
  }

  void _replace(Outfit updated) {
    final current = state.value ?? const <Outfit>[];
    final exists = current.any((item) => item.id == updated.id);
    state = AsyncData([
      for (final item in current)
        if (item.id == updated.id) updated else item,
      if (!exists) updated,
    ]);
  }
}

// --------------------------------------------------- historial y agenda

/// Registros "me lo puse", del más reciente al más antiguo.
final wearsProvider = AsyncNotifierProvider<WearsController, List<OutfitWear>>(
  WearsController.new,
);

class WearsController extends AsyncNotifier<List<OutfitWear>> {
  @override
  Future<List<OutfitWear>> build() =>
      ref.watch(annieRepositoryProvider).getWears();

  bool wasWornOn(String outfitId, CalendarDay day) =>
      (state.value ?? const <OutfitWear>[]).any(
        (w) => w.outfitId == outfitId && w.day == day,
      );

  /// Marca o desmarca "me lo puse" para el día indicado.
  Future<void> toggle(String outfitId, CalendarDay day) async {
    final repository = ref.read(annieRepositoryProvider);
    if (wasWornOn(outfitId, day)) {
      await repository.removeWear(outfitId, day);
    } else {
      await repository.recordWear(outfitId, day);
    }
    state = AsyncData(await repository.getWears());
  }
}

final plansProvider = AsyncNotifierProvider<PlansController, List<OutfitPlan>>(
  PlansController.new,
);

class PlansController extends AsyncNotifier<List<OutfitPlan>> {
  @override
  Future<List<OutfitPlan>> build() =>
      ref.watch(annieRepositoryProvider).getPlans();

  OutfitPlan? planFor(CalendarDay day) {
    for (final plan in state.value ?? const <OutfitPlan>[]) {
      if (plan.day == day) return plan;
    }
    return null;
  }

  Future<void> setPlan(CalendarDay day, String outfitId) async {
    final repository = ref.read(annieRepositoryProvider);
    await repository.setPlan(day, outfitId);
    state = AsyncData(await repository.getPlans());
  }

  Future<void> clear(CalendarDay day) async {
    final repository = ref.read(annieRepositoryProvider);
    await repository.clearPlan(day);
    state = AsyncData(await repository.getPlans());
  }
}

// -------------------------------------------------------------- valoraciones

/// "Me gusta / no me gusta" de las combinaciones recomendadas.
final feedbackProvider =
    AsyncNotifierProvider<FeedbackController, List<OutfitFeedback>>(
      FeedbackController.new,
    );

class FeedbackController extends AsyncNotifier<List<OutfitFeedback>> {
  @override
  Future<List<OutfitFeedback>> build() =>
      ref.watch(annieRepositoryProvider).getFeedback();

  /// Valoración actual de la combinación: `true`, `false` o `null`.
  bool? likedFor(Iterable<String> garmentIds) {
    final key = comboKey(garmentIds);
    for (final entry in state.value ?? const <OutfitFeedback>[]) {
      if (entry.key == key) return entry.liked;
    }
    return null;
  }

  Future<void> set(Iterable<String> garmentIds, bool liked) async {
    final entry = await ref
        .read(annieRepositoryProvider)
        .setFeedback(garmentIds, liked);
    state = AsyncData([
      for (final item in state.value ?? const <OutfitFeedback>[])
        if (item.key != entry.key) item,
      entry,
    ]);
  }

  Future<void> clear(Iterable<String> garmentIds) async {
    await ref.read(annieRepositoryProvider).clearFeedback(garmentIds);
    final key = comboKey(garmentIds);
    state = AsyncData([
      for (final item in state.value ?? const <OutfitFeedback>[])
        if (item.key != key) item,
    ]);
  }
}

// ------------------------------------------------------------ uso de prendas

/// Uso de una prenda según el historial "me lo puse".
class GarmentUsage {
  const GarmentUsage({required this.count, required this.lastWorn});

  final int count;
  final CalendarDay? lastWorn;
}

/// Días sin usar a partir de los cuales una prenda se considera olvidada.
const forgottenAfterDays = 30;

/// Uso por prenda (id → uso), con las prendas que tenía cada outfit el día
/// que se registró.
final garmentUsageProvider = Provider<Map<String, GarmentUsage>>((ref) {
  final wears = ref.watch(wearsProvider).value ?? const <OutfitWear>[];
  final counts = <String, int>{};
  final last = <String, CalendarDay>{};
  for (final wear in wears) {
    for (final id in wear.garmentIds) {
      counts[id] = (counts[id] ?? 0) + 1;
      final previous = last[id];
      if (previous == null || wear.day.compareTo(previous) > 0) {
        last[id] = wear.day;
      }
    }
  }
  return {
    for (final id in counts.keys)
      id: GarmentUsage(count: counts[id]!, lastWorn: last[id]),
  };
});

/// Días desde el último uso (o desde que se agregó, si nunca se usó) cuando
/// la prenda lleva al menos [forgottenAfterDays] sin usarse; si no, `null`.
int? forgottenDays(Garment garment, GarmentUsage? usage, CalendarDay today) {
  final since = usage?.lastWorn ?? CalendarDay.fromDateTime(garment.createdAt);
  final days = since.daysUntil(today);
  return days >= forgottenAfterDays ? days : null;
}

// ------------------------------------------------------------------- perfil

final profileProvider = AsyncNotifierProvider<ProfileController, AnnieProfile>(
  ProfileController.new,
);

class ProfileController extends AsyncNotifier<AnnieProfile> {
  @override
  Future<AnnieProfile> build() =>
      ref.watch(annieRepositoryProvider).getProfile();

  Future<void> saveProfile(AnnieProfile profile) async {
    final saved = await ref.read(annieRepositoryProvider).saveProfile(profile);
    state = AsyncData(saved);
    ref.read(accountActionsProvider).pushProfileInBackground(saved);
  }
}
