import 'dart:typed_data';

import '../../../core/data/annie_catalog.dart';

class Garment {
  const Garment({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    required this.colors,
    required this.seasons,
    required this.occasions,
    required this.createdAt,
    this.favorite = false,
    this.notes = '',
    this.photoBytes,
    this.isDemo = false,
  });

  final String id;
  final String name;
  final GarmentCategory category;
  final GarmentType type;
  final List<GarmentColor> colors;
  final Set<Season> seasons;
  final Set<Occasion> occasions;
  final DateTime createdAt;
  final bool favorite;
  final String notes;
  final Uint8List? photoBytes;
  final bool isDemo;

  Garment copyWith({
    String? id,
    String? name,
    GarmentCategory? category,
    GarmentType? type,
    List<GarmentColor>? colors,
    Set<Season>? seasons,
    Set<Occasion>? occasions,
    DateTime? createdAt,
    bool? favorite,
    String? notes,
    Uint8List? photoBytes,
    bool clearPhoto = false,
    bool? isDemo,
  }) {
    return Garment(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      type: type ?? this.type,
      colors: colors ?? this.colors,
      seasons: seasons ?? this.seasons,
      occasions: occasions ?? this.occasions,
      createdAt: createdAt ?? this.createdAt,
      favorite: favorite ?? this.favorite,
      notes: notes ?? this.notes,
      photoBytes: clearPhoto ? null : photoBytes ?? this.photoBytes,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
