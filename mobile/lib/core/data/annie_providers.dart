import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/outfits/domain/outfit.dart';
import '../../features/profile/domain/annie_profile.dart';
import '../../features/wardrobe/domain/garment.dart';
import 'annie_repository.dart';
import 'local_annie_repository.dart';

final annieRepositoryProvider = Provider<AnnieRepository>(
  (ref) => LocalAnnieRepository(),
);

final garmentsProvider =
    AsyncNotifierProvider<GarmentsController, List<Garment>>(
      GarmentsController.new,
    );

class GarmentsController extends AsyncNotifier<List<Garment>> {
  @override
  Future<List<Garment>> build() =>
      ref.watch(annieRepositoryProvider).getGarments();

  Future<Garment> add(Garment garment) async {
    final repository = ref.read(annieRepositoryProvider);
    final current = state.value ?? await repository.getGarments();
    final saved = await repository.saveGarment(garment);
    state = AsyncData([...current, saved]);
    return saved;
  }

  Future<void> toggleFavorite(Garment garment) async {
    final updated = await ref
        .read(annieRepositoryProvider)
        .setGarmentFavorite(garment.id, !garment.favorite);
    final current = state.requireValue;
    state = AsyncData([
      for (final item in current)
        if (item.id == updated.id) updated else item,
    ]);
  }
}

final outfitsProvider = AsyncNotifierProvider<OutfitsController, List<Outfit>>(
  OutfitsController.new,
);

class OutfitsController extends AsyncNotifier<List<Outfit>> {
  @override
  Future<List<Outfit>> build() =>
      ref.watch(annieRepositoryProvider).getOutfits();

  Future<Outfit> save(Outfit outfit) async {
    final repository = ref.read(annieRepositoryProvider);
    final current = state.value ?? await repository.getOutfits();
    final saved = await repository.saveOutfit(outfit);
    final index = current.indexWhere((item) => item.id == saved.id);
    state = AsyncData([
      for (var i = 0; i < current.length; i++)
        if (i == index) saved else current[i],
      if (index == -1) saved,
    ]);
    return saved;
  }

  Future<void> toggleFavorite(Outfit outfit) async {
    final updated = await ref
        .read(annieRepositoryProvider)
        .setOutfitFavorite(outfit.id, !outfit.favorite);
    final current = state.requireValue;
    state = AsyncData([
      for (final item in current)
        if (item.id == updated.id) updated else item,
    ]);
  }

  Future<void> rate(Outfit outfit, int rating) async {
    final updated = await ref
        .read(annieRepositoryProvider)
        .rateOutfit(outfit.id, outfit.rating == rating ? 0 : rating);
    final current = state.requireValue;
    state = AsyncData([
      for (final item in current)
        if (item.id == updated.id) updated else item,
    ]);
  }
}

final profileProvider =
    AsyncNotifierProvider<ProfileController, AnnieProfile>(
      ProfileController.new,
    );

class ProfileController extends AsyncNotifier<AnnieProfile> {
  @override
  Future<AnnieProfile> build() =>
      ref.watch(annieRepositoryProvider).getProfile();

  Future<void> saveProfile(AnnieProfile profile) async {
    final saved = await ref
        .read(annieRepositoryProvider)
        .saveProfile(profile);
    state = AsyncData(saved);
  }
}
