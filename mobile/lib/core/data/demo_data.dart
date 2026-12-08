import '../../features/outfits/domain/outfit.dart';
import '../../features/profile/domain/annie_profile.dart';
import '../../features/wardrobe/domain/garment.dart';
import 'annie_catalog.dart';

/// Datos de demostración. Se cargan una sola vez en la base local
/// (marcados con `isDemo`) para que la app no arranque vacía.

/// Ids UUID fijos para que los outfits de demostración referencien sus
/// prendas de forma estable.
String demoGarmentId(int n) =>
    '00000000-0000-4000-8000-0000000000${n.toString().padLeft(2, '0')}';

String demoOutfitId(int n) =>
    '00000000-0000-4000-8000-0000000001${n.toString().padLeft(2, '0')}';

const demoProfileId = '00000000-0000-4000-8000-000000000200';

final demoProfile = AnnieProfile(
  name: 'Anderson Robles',
  email: 'anderson@demo.annie',
  memberSince: DateTime(2026, 3, 14),
  styles: {StylePreference.minimal, StylePreference.classic},
  favoriteColors: {
    GarmentColor.beige,
    GarmentColor.lavender,
    GarmentColor.camel,
  },
);

List<Garment> demoGarments() => [
  _garment(
    1,
    'Camiseta básica',
    GarmentCategory.tops,
    GarmentType.tshirt,
    [GarmentColor.white],
    Season.values,
    [Occasion.casual, Occasion.sport],
    20,
    favorite: true,
    notes: 'Algodón orgánico.',
  ),
  _garment(
    2,
    'Camisa de lino',
    GarmentCategory.tops,
    GarmentType.shirt,
    [GarmentColor.beige],
    [Season.spring, Season.summer],
    [Occasion.work, Occasion.casual],
    18,
  ),
  _garment(
    3,
    'Suéter de punto',
    GarmentCategory.tops,
    GarmentType.sweater,
    [GarmentColor.lavender],
    [Season.autumn, Season.winter],
    [Occasion.casual, Occasion.work],
    22,
    favorite: true,
  ),
  _garment(
    4,
    'Blusa satinada',
    GarmentCategory.tops,
    GarmentType.blouse,
    [GarmentColor.burgundy],
    [Season.autumn, Season.winter],
    [Occasion.work, Occasion.party],
    30,
  ),
  _garment(
    5,
    'Jean recto',
    GarmentCategory.bottoms,
    GarmentType.jeans,
    [GarmentColor.denim],
    Season.values,
    [Occasion.casual],
    12,
    favorite: true,
    notes: 'Tiro alto.',
  ),
  _garment(
    6,
    'Pantalón sastre',
    GarmentCategory.bottoms,
    GarmentType.pants,
    [GarmentColor.black],
    [Season.spring, Season.autumn, Season.winter],
    [Occasion.work, Occasion.formal],
    5,
  ),
  _garment(
    7,
    'Falda midi plisada',
    GarmentCategory.bottoms,
    GarmentType.skirt,
    [GarmentColor.olive],
    [Season.spring, Season.autumn],
    [Occasion.casual, Occasion.work],
    10,
  ),
  _garment(
    8,
    'Vestido midi',
    GarmentCategory.dresses,
    GarmentType.dress,
    [GarmentColor.terracotta],
    [Season.spring, Season.summer],
    [Occasion.party, Occasion.casual],
    24,
    favorite: true,
    notes: 'Ideal para cenas al aire libre.',
  ),
  _garment(
    9,
    'Blazer estructurado',
    GarmentCategory.outerwear,
    GarmentType.blazer,
    [GarmentColor.camel],
    [Season.spring, Season.autumn],
    [Occasion.work, Occasion.formal],
    28,
  ),
  _garment(
    10,
    'Abrigo largo',
    GarmentCategory.outerwear,
    GarmentType.coat,
    [GarmentColor.gray],
    [Season.autumn, Season.winter],
    [Occasion.work, Occasion.formal, Occasion.casual],
    15,
    notes: 'Lana mezclada.',
  ),
  _garment(
    11,
    'Tenis blancos',
    GarmentCategory.shoes,
    GarmentType.sneakers,
    [GarmentColor.white],
    [Season.spring, Season.summer, Season.autumn],
    [Occasion.casual, Occasion.sport],
    8,
  ),
  _garment(
    12,
    'Botines de cuero',
    GarmentCategory.shoes,
    GarmentType.boots,
    [GarmentColor.black],
    [Season.autumn, Season.winter],
    [Occasion.work, Occasion.casual, Occasion.formal],
    21,
    favorite: true,
  ),
  _garment(
    13,
    'Bolso de mano',
    GarmentCategory.accessories,
    GarmentType.bag,
    [GarmentColor.mustard],
    Season.values,
    [Occasion.casual, Occasion.work, Occasion.party],
    2,
  ),
  _garment(
    14,
    'Bufanda suave',
    GarmentCategory.accessories,
    GarmentType.scarf,
    [GarmentColor.pink],
    [Season.autumn, Season.winter],
    [Occasion.casual],
    16,
  ),
];

Garment _garment(
  int n,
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
    id: demoGarmentId(n),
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

List<Outfit> demoOutfits() => [
  _outfit(
    1,
    'Oficina luminosa',
    [2, 6, 9, 12],
    Occasion.work,
    OutfitOrigin.recommended,
    21,
    favorite: true,
    rating: 5,
  ),
  _outfit(
    2,
    'Fin de semana relajado',
    [1, 5, 11, 13],
    Occasion.casual,
    OutfitOrigin.recommended,
    19,
    rating: 4,
  ),
  _outfit(
    3,
    'Tarde de otoño',
    [3, 7, 12, 14],
    Occasion.casual,
    OutfitOrigin.recommended,
    23,
    favorite: true,
  ),
  _outfit(
    4,
    'Cena al aire libre',
    [8, 13, 12],
    Occasion.party,
    OutfitOrigin.user,
    12,
    rating: 4,
  ),
  _outfit(
    5,
    'Invierno elegante',
    [4, 6, 10, 12],
    Occasion.formal,
    OutfitOrigin.recommended,
    8,
    rating: 3,
  ),
  _outfit(
    6,
    'Paseo de primavera',
    [2, 7, 11],
    Occasion.casual,
    OutfitOrigin.user,
    1,
  ),
];

Outfit _outfit(
  int n,
  String name,
  List<int> garments,
  Occasion occasion,
  OutfitOrigin origin,
  int day, {
  bool favorite = false,
  int rating = 0,
}) {
  return Outfit(
    id: demoOutfitId(n),
    name: name,
    garmentIds: [for (final g in garments) demoGarmentId(g)],
    occasion: occasion,
    origin: origin,
    createdAt: DateTime.utc(2026, 11, day),
    favorite: favorite,
    rating: rating,
    isDemo: true,
  );
}
