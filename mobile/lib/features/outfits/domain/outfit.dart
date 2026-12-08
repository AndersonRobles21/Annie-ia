import '../../../core/data/annie_catalog.dart';

enum OutfitOrigin { recommended, user }

class Outfit {
  const Outfit({
    required this.id,
    required this.name,
    required this.garmentIds,
    required this.occasion,
    required this.origin,
    required this.createdAt,
    this.favorite = false,
    this.rating = 0,
    this.isDemo = false,
  });

  final String id;
  final String name;
  final List<String> garmentIds;
  final Occasion occasion;
  final OutfitOrigin origin;
  final DateTime createdAt;
  final bool favorite;
  final int rating;
  final bool isDemo;

  Outfit copyWith({
    String? id,
    String? name,
    List<String>? garmentIds,
    Occasion? occasion,
    OutfitOrigin? origin,
    DateTime? createdAt,
    bool? favorite,
    int? rating,
    bool? isDemo,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      garmentIds: garmentIds ?? this.garmentIds,
      occasion: occasion ?? this.occasion,
      origin: origin ?? this.origin,
      createdAt: createdAt ?? this.createdAt,
      favorite: favorite ?? this.favorite,
      rating: rating ?? this.rating,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
