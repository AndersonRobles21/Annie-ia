import '../../../core/data/annie_catalog.dart';

class AnnieProfile {
  const AnnieProfile({
    required this.name,
    required this.email,
    required this.memberSince,
    required this.styles,
    required this.favoriteColors,
  });

  final String name;
  final String email;
  final DateTime memberSince;
  final Set<StylePreference> styles;
  final Set<GarmentColor> favoriteColors;

  static final demo = AnnieProfile(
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

  AnnieProfile copyWith({
    String? name,
    String? email,
    DateTime? memberSince,
    Set<StylePreference>? styles,
    Set<GarmentColor>? favoriteColors,
  }) {
    return AnnieProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      memberSince: memberSince ?? this.memberSince,
      styles: styles ?? this.styles,
      favoriteColors: favoriteColors ?? this.favoriteColors,
    );
  }
}
