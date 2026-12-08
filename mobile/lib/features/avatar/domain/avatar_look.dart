import 'dart:ui';

import '../../../core/data/annie_catalog.dart';
import '../../wardrobe/domain/garment.dart';

/// Postura del avatar.
enum AvatarPose {
  standing('De pie'),
  waving('Saludando'),
  handsOnHips('Manos en la cintura'),
  casual('Casual'),
  armsCrossed('Brazos cruzados'),
  cheering('Celebrando');

  const AvatarPose(this.label);

  final String label;
}

/// Prenda de arriba tal como se dibuja.
enum TopKind {
  /// Manga corta y cuello redondo.
  tshirt,

  /// Manga larga con cuello y botones.
  shirt,

  /// Manga larga, cuello y puños de punto.
  sweater,

  /// Escote en V y manga tres cuartos.
  blouse,

  /// Parte de arriba del vestido (manga corta, escote redondo).
  dress,
}

enum OuterKind { blazer, coat }

enum BottomKind { pants, jeans, skirt, dress }

enum ShoeKind { plain, sneakers, boots }

/// Cómo se ve un outfit en el avatar: qué se dibuja y de qué color.
class AvatarLook {
  const AvatarLook({
    required this.top,
    required this.topColor,
    required this.bottom,
    required this.bottomColor,
    this.outer,
    this.outerColor,
    this.shoes = ShoeKind.plain,
    this.shoesColor = defaultShoes,
    this.scarfColor,
    this.bagColor,
    this.missingTop = false,
    this.missingBottom = false,
  });

  /// Traduce las prendas a lo que dibuja el avatar. Lo que falta se viste
  /// con prendas neutras (camiseta y pantalón grises).
  factory AvatarLook.fromGarments(List<Garment> garments) {
    Garment? first(GarmentCategory category) {
      for (final g in garments) {
        if (g.category == category) return g;
      }
      return null;
    }

    Garment? firstOfType(GarmentType type) {
      for (final g in garments) {
        if (g.type == type) return g;
      }
      return null;
    }

    Color colorOf(Garment g) => g.colors.first.value;
    final top = first(GarmentCategory.tops);
    final outer = first(GarmentCategory.outerwear);
    final dress = first(GarmentCategory.dresses);
    final bottom = first(GarmentCategory.bottoms);
    final shoes = first(GarmentCategory.shoes);
    final scarf = firstOfType(GarmentType.scarf);
    final bag = firstOfType(GarmentType.bag);

    final TopKind topKind;
    final Color topColor;
    if (top != null) {
      topKind = switch (top.type) {
        GarmentType.shirt => TopKind.shirt,
        GarmentType.sweater => TopKind.sweater,
        GarmentType.blouse => TopKind.blouse,
        _ => TopKind.tshirt,
      };
      topColor = colorOf(top);
    } else if (dress != null) {
      topKind = TopKind.dress;
      topColor = colorOf(dress);
    } else {
      topKind = TopKind.tshirt;
      topColor = neutralClothes;
    }

    final BottomKind bottomKind;
    final Color bottomColor;
    if (bottom != null) {
      bottomKind = switch (bottom.type) {
        GarmentType.jeans => BottomKind.jeans,
        GarmentType.skirt => BottomKind.skirt,
        _ => BottomKind.pants,
      };
      bottomColor = colorOf(bottom);
    } else if (dress != null) {
      bottomKind = BottomKind.dress;
      bottomColor = colorOf(dress);
    } else {
      bottomKind = BottomKind.pants;
      bottomColor = neutralClothes;
    }

    return AvatarLook(
      top: topKind,
      topColor: topColor,
      bottom: bottomKind,
      bottomColor: bottomColor,
      outer: outer == null
          ? null
          : (outer.type == GarmentType.coat
                ? OuterKind.coat
                : OuterKind.blazer),
      outerColor: outer == null ? null : colorOf(outer),
      shoes: shoes == null
          ? ShoeKind.plain
          : (shoes.type == GarmentType.boots
                ? ShoeKind.boots
                : ShoeKind.sneakers),
      shoesColor: shoes == null ? defaultShoes : colorOf(shoes),
      scarfColor: scarf == null ? null : colorOf(scarf),
      bagColor: bag == null ? null : colorOf(bag),
      missingTop: outer == null && top == null && dress == null,
      missingBottom: bottom == null && dress == null,
    );
  }

  /// Sin prendas: ropa neutra.
  static const empty = AvatarLook(
    top: TopKind.tshirt,
    topColor: neutralClothes,
    bottom: BottomKind.pants,
    bottomColor: neutralClothes,
    missingTop: true,
    missingBottom: true,
  );

  /// Color neutro para la parte que el outfit no incluye.
  static const neutralClothes = Color(0xFFD5DAE0);
  static const defaultShoes = Color(0xFF4A4650);

  final TopKind top;
  final Color topColor;
  final BottomKind bottom;
  final Color bottomColor;
  final OuterKind? outer;
  final Color? outerColor;
  final ShoeKind shoes;
  final Color shoesColor;
  final Color? scarfColor;
  final Color? bagColor;
  final bool missingTop;
  final bool missingBottom;

  @override
  bool operator ==(Object other) =>
      other is AvatarLook &&
      other.top == top &&
      other.topColor == topColor &&
      other.bottom == bottom &&
      other.bottomColor == bottomColor &&
      other.outer == outer &&
      other.outerColor == outerColor &&
      other.shoes == shoes &&
      other.shoesColor == shoesColor &&
      other.scarfColor == scarfColor &&
      other.bagColor == bagColor;

  @override
  int get hashCode => Object.hash(
    top,
    topColor,
    bottom,
    bottomColor,
    outer,
    outerColor,
    shoes,
    shoesColor,
    scarfColor,
    bagColor,
  );
}
