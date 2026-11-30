import '../../features/outfits/domain/outfit.dart';
import '../../features/profile/domain/annie_profile.dart';
import '../../features/wardrobe/domain/garment.dart';

abstract interface class AnnieRepository {
  Future<List<Garment>> getGarments();
  Future<Garment> saveGarment(Garment garment);
  Future<Garment> setGarmentFavorite(String id, bool favorite);

  Future<List<Outfit>> getOutfits();
  Future<Outfit> saveOutfit(Outfit outfit);
  Future<Outfit> setOutfitFavorite(String id, bool favorite);
  Future<Outfit> rateOutfit(String id, int rating);

  Future<AnnieProfile> getProfile();
  Future<AnnieProfile> saveProfile(AnnieProfile profile);
}
