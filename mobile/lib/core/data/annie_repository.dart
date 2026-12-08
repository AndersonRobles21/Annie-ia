import '../../features/outfits/domain/outfit.dart';
import '../../features/outfits/domain/outfit_calendar.dart';
import '../../features/profile/domain/annie_profile.dart';
import '../../features/recommendations/domain/outfit_feedback.dart';
import '../../features/wardrobe/domain/garment.dart';
import 'annie_catalog.dart';

/// Acceso a los datos de ANNIE. La implementación actual es local (SQLite);
/// una futura sincronización con Supabase debe respetar esta interfaz para
/// que las pantallas no cambien.
abstract interface class AnnieRepository {
  Future<List<Garment>> getGarments();

  /// Crea o actualiza la prenda (incluida la referencia a su foto).
  Future<Garment> saveGarment(Garment garment);
  Future<Garment> setGarmentFavorite(String id, bool favorite);
  Future<Garment> setGarmentStatus(String id, GarmentStatus status);

  /// Elimina la prenda y la quita de los outfits que la usan. Los outfits que
  /// se quedan sin prendas también se eliminan. Devuelve la foto que tenía
  /// para que quien llama borre sus archivos.
  Future<GarmentPhoto?> deleteGarment(String id);

  Future<List<Outfit>> getOutfits();
  Future<Outfit> saveOutfit(Outfit outfit);
  Future<Outfit> setOutfitFavorite(String id, bool favorite);
  Future<Outfit> rateOutfit(String id, int rating);
  Future<void> deleteOutfit(String id);

  Future<AnnieProfile> getProfile();
  Future<AnnieProfile> saveProfile(AnnieProfile profile);

  Future<List<OutfitWear>> getWears();
  Future<OutfitWear> recordWear(String outfitId, CalendarDay day);
  Future<void> removeWear(String outfitId, CalendarDay day);

  Future<List<OutfitPlan>> getPlans();
  Future<OutfitPlan> setPlan(CalendarDay day, String outfitId);
  Future<void> clearPlan(CalendarDay day);

  /// Valoraciones "me gusta / no me gusta" de combinaciones de prendas.
  Future<List<OutfitFeedback>> getFeedback();

  /// Guarda la valoración de la combinación (reemplaza la anterior).
  Future<OutfitFeedback> setFeedback(Iterable<String> garmentIds, bool liked);

  /// Quita la valoración de la combinación, si la había.
  Future<void> clearFeedback(Iterable<String> garmentIds);

  /// Elimina las prendas y outfits de ejemplo (`isDemo`) sin tocar los del
  /// usuario. Devuelve las fotos de prendas eliminadas para borrar sus
  /// archivos.
  Future<List<GarmentPhoto>> clearDemoData();

  /// Agrega las prendas y outfits de ejemplo (sin tocar el perfil). Los que
  /// ya existan no se duplican.
  Future<void> addDemoData();

  Future<String?> getSetting(String key);
  Future<void> setSetting(String key, String value);
}
