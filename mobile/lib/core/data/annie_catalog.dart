import 'package:flutter/material.dart';

enum GarmentCategory {
  tops('tops', 'Partes de arriba', 'Arriba'),
  bottoms('bottoms', 'Partes de abajo', 'Abajo'),
  dresses('dresses', 'Vestidos', 'Vestidos'),
  outerwear('outerwear', 'Abrigos y chaquetas', 'Abrigos'),
  shoes('shoes', 'Calzado', 'Calzado'),
  accessories('accessories', 'Accesorios', 'Accesorios');

  const GarmentCategory(this.id, this.label, this.shortLabel);

  final String id;
  final String label;
  final String shortLabel;
}

enum GarmentType {
  tshirt('Camiseta', GarmentCategory.tops),
  shirt('Camisa', GarmentCategory.tops),
  sweater('Suéter', GarmentCategory.tops),
  blouse('Blusa', GarmentCategory.tops),
  pants('Pantalón', GarmentCategory.bottoms),
  jeans('Jean', GarmentCategory.bottoms),
  skirt('Falda', GarmentCategory.bottoms),
  dress('Vestido', GarmentCategory.dresses),
  blazer('Blazer', GarmentCategory.outerwear),
  coat('Abrigo', GarmentCategory.outerwear),
  sneakers('Tenis', GarmentCategory.shoes),
  boots('Botines', GarmentCategory.shoes),
  bag('Bolso', GarmentCategory.accessories),
  scarf('Bufanda', GarmentCategory.accessories);

  const GarmentType(this.label, this.category);

  final String label;
  final GarmentCategory category;

  static List<GarmentType> forCategory(GarmentCategory category) =>
      values.where((type) => type.category == category).toList();
}

enum GarmentColor {
  black('Negro', Color(0xFF24212A)),
  white('Blanco', Color(0xFFF4F1EA)),
  beige('Beige', Color(0xFFD9C4A4)),
  camel('Camel', Color(0xFFB88A55)),
  gray('Gris', Color(0xFF8E8D93)),
  navy('Azul marino', Color(0xFF263652)),
  denim('Denim', Color(0xFF4C6F96)),
  olive('Verde oliva', Color(0xFF6A7047)),
  burgundy('Burdeos', Color(0xFF7C2A3C)),
  terracotta('Terracota', Color(0xFFB9613F)),
  mustard('Mostaza', Color(0xFFD2A239)),
  pink('Rosa', Color(0xFFE5B3C0)),
  lavender('Lavanda', Color(0xFFC2AEE0));

  const GarmentColor(this.label, this.value);

  final String label;
  final Color value;

  bool get isLight =>
      value.computeLuminance() > 0.68 || this == white || this == beige;
}

/// Disponibilidad de una prenda; las sugerencias diarias solo usan las
/// disponibles.
enum GarmentStatus {
  available('Disponible', Icons.check_circle_outline),
  laundry('En lavandería', Icons.local_laundry_service_outlined),
  lent('Prestada', Icons.handshake_outlined);

  const GarmentStatus(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum Season {
  spring('Primavera'),
  summer('Verano'),
  autumn('Otoño'),
  winter('Invierno');

  const Season(this.label);

  final String label;
}

enum Occasion {
  casual('Casual'),
  work('Trabajo'),
  formal('Formal'),
  party('Fiesta'),
  sport('Deporte');

  const Occasion(this.label);

  final String label;
}

enum StylePreference {
  classic('Clásico'),
  minimal('Minimalista'),
  casual('Casual'),
  romantic('Romántico'),
  urban('Urbano'),
  boho('Bohemio'),
  sporty('Deportivo');

  const StylePreference(this.label);

  final String label;
}
