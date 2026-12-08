import '../../features/outfits/domain/outfit.dart';
import '../../features/outfits/domain/outfit_calendar.dart';
import '../../features/profile/domain/annie_profile.dart';
import '../../features/recommendations/domain/outfit_feedback.dart';
import '../../features/wardrobe/domain/garment.dart';
import 'annie_catalog.dart';
import 'annie_repository.dart';
import 'demo_data.dart';
import 'ids.dart';

/// Repositorio en memoria (se pierde al cerrar la app). Se usa en pruebas de
/// interfaz; la app usa `DriftAnnieRepository`.
class InMemoryAnnieRepository implements AnnieRepository {
  InMemoryAnnieRepository({bool withDemoData = true})
    : _garments = withDemoData ? demoGarments() : [],
      _outfits = withDemoData ? demoOutfits() : [];

  final List<Garment> _garments;
  final List<Outfit> _outfits;
  final List<OutfitWear> _wears = [];
  final Map<CalendarDay, OutfitPlan> _plans = {};
  final Map<String, String> _settings = {};
  final Map<String, OutfitFeedback> _feedback = {};
  AnnieProfile _profile = demoProfile;

  @override
  Future<List<Garment>> getGarments() async => List.unmodifiable(_garments);

  @override
  Future<Garment> saveGarment(Garment garment) async {
    final index = _garments.indexWhere((item) => item.id == garment.id);
    if (index == -1) {
      _garments.add(garment);
    } else {
      _garments[index] = garment;
    }
    return garment;
  }

  @override
  Future<Garment> setGarmentFavorite(String id, bool favorite) =>
      _updateGarment(id, (g) => g.copyWith(favorite: favorite));

  @override
  Future<Garment> setGarmentStatus(String id, GarmentStatus status) =>
      _updateGarment(id, (g) => g.copyWith(status: status));

  Future<Garment> _updateGarment(
    String id,
    Garment Function(Garment) change,
  ) async {
    final index = _garments.indexWhere((item) => item.id == id);
    if (index == -1) throw StateError('No existe la prenda $id.');
    return _garments[index] = change(_garments[index]);
  }

  @override
  Future<GarmentPhoto?> deleteGarment(String id) async {
    final index = _garments.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final photo = _garments.removeAt(index).photo;
    for (var i = _outfits.length - 1; i >= 0; i--) {
      final outfit = _outfits[i];
      if (!outfit.garmentIds.contains(id)) continue;
      final remaining = [...outfit.garmentIds]..remove(id);
      if (remaining.isEmpty) {
        await deleteOutfit(outfit.id);
      } else {
        _outfits[i] = outfit.copyWith(garmentIds: remaining);
      }
    }
    return photo;
  }

  @override
  Future<List<Outfit>> getOutfits() async => List.unmodifiable(_outfits);

  @override
  Future<Outfit> saveOutfit(Outfit outfit) async {
    final index = _outfits.indexWhere((item) => item.id == outfit.id);
    if (index == -1) {
      _outfits.add(outfit);
    } else {
      _outfits[index] = outfit;
    }
    return outfit;
  }

  @override
  Future<Outfit> setOutfitFavorite(String id, bool favorite) =>
      _updateOutfit(id, (o) => o.copyWith(favorite: favorite));

  @override
  Future<Outfit> rateOutfit(String id, int rating) {
    if (rating < 0 || rating > 5) {
      throw RangeError.range(rating, 0, 5, 'rating');
    }
    return _updateOutfit(id, (o) => o.copyWith(rating: rating));
  }

  Future<Outfit> _updateOutfit(
    String id,
    Outfit Function(Outfit) change,
  ) async {
    final index = _outfits.indexWhere((item) => item.id == id);
    if (index == -1) throw StateError('No existe el outfit $id.');
    return _outfits[index] = change(_outfits[index]);
  }

  @override
  Future<void> deleteOutfit(String id) async {
    _outfits.removeWhere((item) => item.id == id);
    _wears.removeWhere((wear) => wear.outfitId == id);
    _plans.removeWhere((_, plan) => plan.outfitId == id);
  }

  @override
  Future<AnnieProfile> getProfile() async => _profile;

  @override
  Future<AnnieProfile> saveProfile(AnnieProfile profile) async =>
      _profile = profile;

  @override
  Future<List<OutfitWear>> getWears() async => List.unmodifiable(_wears);

  @override
  Future<OutfitWear> recordWear(String outfitId, CalendarDay day) async {
    final existing = _wears.where(
      (w) => w.outfitId == outfitId && w.day == day,
    );
    if (existing.isNotEmpty) return existing.first;
    final outfit = _outfits.where((o) => o.id == outfitId);
    final wear = OutfitWear(
      id: newId(),
      outfitId: outfitId,
      day: day,
      garmentIds: outfit.isEmpty ? const [] : List.of(outfit.first.garmentIds),
    );
    _wears.add(wear);
    return wear;
  }

  @override
  Future<void> removeWear(String outfitId, CalendarDay day) async =>
      _wears.removeWhere((w) => w.outfitId == outfitId && w.day == day);

  @override
  Future<List<OutfitPlan>> getPlans() async => List.unmodifiable(_plans.values);

  @override
  Future<OutfitPlan> setPlan(CalendarDay day, String outfitId) async =>
      _plans[day] = OutfitPlan(day: day, outfitId: outfitId);

  @override
  Future<void> clearPlan(CalendarDay day) async => _plans.remove(day);

  @override
  Future<List<GarmentPhoto>> clearDemoData() async {
    final photos = <GarmentPhoto>[];
    for (final garment in [..._garments.where((g) => g.isDemo)]) {
      final photo = await deleteGarment(garment.id);
      if (photo != null) photos.add(photo);
    }
    for (final outfit in [..._outfits.where((o) => o.isDemo)]) {
      await deleteOutfit(outfit.id);
    }
    return photos;
  }

  @override
  Future<void> addDemoData() async {
    for (final garment in demoGarments()) {
      if (!_garments.any((g) => g.id == garment.id)) _garments.add(garment);
    }
    for (final outfit in demoOutfits()) {
      if (!_outfits.any((o) => o.id == outfit.id)) _outfits.add(outfit);
    }
  }

  @override
  Future<List<OutfitFeedback>> getFeedback() async =>
      List.unmodifiable(_feedback.values);

  @override
  Future<OutfitFeedback> setFeedback(
    Iterable<String> garmentIds,
    bool liked,
  ) async {
    final entry = OutfitFeedback(
      garmentIds: garmentIds,
      liked: liked,
      updatedAt: DateTime.now(),
    );
    return _feedback[entry.key] = entry;
  }

  @override
  Future<void> clearFeedback(Iterable<String> garmentIds) async =>
      _feedback.remove(comboKey(garmentIds));

  @override
  Future<String?> getSetting(String key) async => _settings[key];

  @override
  Future<void> setSetting(String key, String value) async =>
      _settings[key] = value;
}
