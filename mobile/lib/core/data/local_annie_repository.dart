import '../../features/outfits/domain/outfit.dart';
import '../../features/profile/domain/annie_profile.dart';
import '../../features/wardrobe/domain/garment.dart';
import 'annie_catalog.dart';
import 'annie_repository.dart';

class LocalAnnieRepository implements AnnieRepository {
  final List<Garment> _garments = _demoGarments();
  final List<Outfit> _outfits = _demoOutfits();
  AnnieProfile _profile = AnnieProfile.demo;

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
  Future<Garment> setGarmentFavorite(String id, bool favorite) async {
    final index = _garments.indexWhere((item) => item.id == id);
    if (index == -1) throw StateError('No existe la prenda $id.');
    final updated = _garments[index].copyWith(favorite: favorite);
    _garments[index] = updated;
    return updated;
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
  Future<Outfit> setOutfitFavorite(String id, bool favorite) async {
    final index = _outfits.indexWhere((item) => item.id == id);
    if (index == -1) throw StateError('No existe el outfit $id.');
    final updated = _outfits[index].copyWith(favorite: favorite);
    _outfits[index] = updated;
    return updated;
  }

  @override
  Future<Outfit> rateOutfit(String id, int rating) async {
    if (rating < 0 || rating > 5) {
      throw RangeError.range(rating, 0, 5, 'rating');
    }
    final index = _outfits.indexWhere((item) => item.id == id);
    if (index == -1) throw StateError('No existe el outfit $id.');
    final updated = _outfits[index].copyWith(rating: rating);
    _outfits[index] = updated;
    return updated;
  }

  @override
  Future<AnnieProfile> getProfile() async => _profile;

  @override
  Future<AnnieProfile> saveProfile(AnnieProfile profile) async {
    _profile = profile;
    return _profile;
  }
}

List<Garment> _demoGarments() => [
  _garment('g01', 'Camiseta básica', GarmentCategory.tops, GarmentType.tshirt, [GarmentColor.white], Season.values, [Occasion.casual, Occasion.sport], 20, favorite: true, notes: 'Algodón orgánico.'),
  _garment('g02', 'Camisa de lino', GarmentCategory.tops, GarmentType.shirt, [GarmentColor.beige], [Season.spring, Season.summer], [Occasion.work, Occasion.casual], 18),
  _garment('g03', 'Suéter de punto', GarmentCategory.tops, GarmentType.sweater, [GarmentColor.lavender], [Season.autumn, Season.winter], [Occasion.casual, Occasion.work], 22, favorite: true),
  _garment('g04', 'Blusa satinada', GarmentCategory.tops, GarmentType.blouse, [GarmentColor.burgundy], [Season.autumn, Season.winter], [Occasion.work, Occasion.party], 30),
  _garment('g05', 'Jean recto', GarmentCategory.bottoms, GarmentType.jeans, [GarmentColor.denim], Season.values, [Occasion.casual], 12, favorite: true, notes: 'Tiro alto.'),
  _garment('g06', 'Pantalón sastre', GarmentCategory.bottoms, GarmentType.pants, [GarmentColor.black], [Season.spring, Season.autumn, Season.winter], [Occasion.work, Occasion.formal], 5),
  _garment('g07', 'Falda midi plisada', GarmentCategory.bottoms, GarmentType.skirt, [GarmentColor.olive], [Season.spring, Season.autumn], [Occasion.casual, Occasion.work], 10),
  _garment('g08', 'Vestido midi', GarmentCategory.dresses, GarmentType.dress, [GarmentColor.terracotta], [Season.spring, Season.summer], [Occasion.party, Occasion.casual], 24, favorite: true, notes: 'Ideal para cenas al aire libre.'),
  _garment('g09', 'Blazer estructurado', GarmentCategory.outerwear, GarmentType.blazer, [GarmentColor.camel], [Season.spring, Season.autumn], [Occasion.work, Occasion.formal], 28),
  _garment('g10', 'Abrigo largo', GarmentCategory.outerwear, GarmentType.coat, [GarmentColor.gray], [Season.autumn, Season.winter], [Occasion.work, Occasion.formal, Occasion.casual], 15, notes: 'Lana mezclada.'),
  _garment('g11', 'Tenis blancos', GarmentCategory.shoes, GarmentType.sneakers, [GarmentColor.white], [Season.spring, Season.summer, Season.autumn], [Occasion.casual, Occasion.sport], 8),
  _garment('g12', 'Botines de cuero', GarmentCategory.shoes, GarmentType.boots, [GarmentColor.black], [Season.autumn, Season.winter], [Occasion.work, Occasion.casual, Occasion.formal], 21, favorite: true),
  _garment('g13', 'Bolso de mano', GarmentCategory.accessories, GarmentType.bag, [GarmentColor.mustard], Season.values, [Occasion.casual, Occasion.work, Occasion.party], 2),
  _garment('g14', 'Bufanda suave', GarmentCategory.accessories, GarmentType.scarf, [GarmentColor.pink], [Season.autumn, Season.winter], [Occasion.casual], 16),
];

Garment _garment(
  String id,
  String name,
  GarmentCategory category,
  GarmentType type,
  List<GarmentColor> colors,
  Iterable<Season> seasons,
  List<Occasion> occasions,
  int day, {
  bool favorite = false,
  String notes = '',
}) {
  return Garment(
    id: id,
    name: name,
    category: category,
    type: type,
    colors: colors,
    seasons: seasons.toSet(),
    occasions: occasions.toSet(),
    createdAt: DateTime.utc(2026, 11, day),
    favorite: favorite,
    notes: notes,
    isDemo: true,
  );
}

List<Outfit> _demoOutfits() => [
  _outfit('o01', 'Oficina luminosa', ['g02', 'g06', 'g09', 'g12'], Occasion.work, OutfitOrigin.recommended, 21, favorite: true, rating: 5),
  _outfit('o02', 'Fin de semana relajado', ['g01', 'g05', 'g11', 'g13'], Occasion.casual, OutfitOrigin.recommended, 19, rating: 4),
  _outfit('o03', 'Tarde de otoño', ['g03', 'g07', 'g12', 'g14'], Occasion.casual, OutfitOrigin.recommended, 23, favorite: true),
  _outfit('o04', 'Cena al aire libre', ['g08', 'g13', 'g12'], Occasion.party, OutfitOrigin.user, 12, rating: 4),
  _outfit('o05', 'Invierno elegante', ['g04', 'g06', 'g10', 'g12'], Occasion.formal, OutfitOrigin.recommended, 8, rating: 3),
  _outfit('o06', 'Paseo de primavera', ['g02', 'g07', 'g11'], Occasion.casual, OutfitOrigin.user, 1),
];

Outfit _outfit(
  String id,
  String name,
  List<String> garmentIds,
  Occasion occasion,
  OutfitOrigin origin,
  int day, {
  bool favorite = false,
  int rating = 0,
}) {
  return Outfit(
    id: id,
    name: name,
    garmentIds: garmentIds,
    occasion: occasion,
    origin: origin,
    createdAt: DateTime.utc(2026, 11, day),
    favorite: favorite,
    rating: rating,
  );
}
