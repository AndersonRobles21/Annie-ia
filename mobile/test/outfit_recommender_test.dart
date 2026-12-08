import 'package:annie_mobile/core/data/annie_catalog.dart';
import 'package:annie_mobile/features/outfits/domain/outfit.dart';
import 'package:annie_mobile/features/outfits/domain/outfit_calendar.dart';
import 'package:annie_mobile/features/recommendations/domain/outfit_feedback.dart';
import 'package:annie_mobile/features/recommendations/domain/outfit_recommender.dart';
import 'package:annie_mobile/features/wardrobe/domain/garment.dart';
import 'package:annie_mobile/features/weather/domain/weather.dart';
import 'package:flutter_test/flutter_test.dart';

Garment g(
  String id,
  GarmentType type, {
  GarmentColor color = GarmentColor.black,
  Set<Season> seasons = const {},
  Set<Occasion> occasions = const {Occasion.casual},
  GarmentStatus status = GarmentStatus.available,
  bool favorite = false,
}) => Garment(
  id: id,
  name: '${type.label} $id',
  category: type.category,
  type: type,
  colors: [color],
  seasons: seasons,
  occasions: occasions,
  createdAt: DateTime(2026, 12),
  status: status,
  favorite: favorite,
);

OutfitFeedback fb(List<String> ids, {required bool liked}) =>
    OutfitFeedback(garmentIds: ids, liked: liked, updatedAt: DateTime(2026));

final today = CalendarDay(2026, 12, 7);

void main() {
  group('reglas', () {
    test('arriba + abajo + calzado, o vestido + calzado', () {
      final garments = [
        g('t1', GarmentType.tshirt),
        g('b1', GarmentType.jeans, color: GarmentColor.denim),
        g('d1', GarmentType.dress),
        g('s1', GarmentType.sneakers, color: GarmentColor.white),
      ];
      final ideas = OutfitRecommender(
        garments: garments,
        today: today,
      ).recommend();
      expect(ideas.map((i) => i.key).toSet(), {
        comboKey(['t1', 'b1', 's1']),
        comboKey(['d1', 's1']),
      });
    });

    test('no usa prendas en lavandería o prestadas', () {
      final ideas = OutfitRecommender(
        garments: [
          g('t1', GarmentType.tshirt),
          g('t2', GarmentType.shirt, status: GarmentStatus.laundry),
          g('b1', GarmentType.pants, status: GarmentStatus.lent),
          g('b2', GarmentType.jeans),
        ],
        today: today,
      ).recommend();
      expect(ideas.single.garmentIds, ['t1', 'b2']);
    });

    test('arriba y abajo deben compartir una ocasión', () {
      final ideas = OutfitRecommender(
        garments: [
          g('t1', GarmentType.blouse, occasions: {Occasion.formal}),
          g('b1', GarmentType.jeans, occasions: {Occasion.sport}),
        ],
        today: today,
      ).recommend();
      expect(ideas, isEmpty);
    });

    test('abrigo con frío o lluvia, nunca con calor', () {
      final garments = [
        g('t1', GarmentType.sweater),
        g('b1', GarmentType.pants),
        g('c1', GarmentType.coat),
      ];
      List<String> idsFor(WeatherKind w) => OutfitRecommender(
        garments: garments,
        weather: w,
        today: today,
      ).recommend().first.garmentIds;
      expect(idsFor(WeatherKind.cold), contains('c1'));
      expect(idsFor(WeatherKind.rain), contains('c1'));
      expect(idsFor(WeatherKind.hot), isNot(contains('c1')));
    });

    test('prefiere prendas de la temporada del clima', () {
      final ideas = OutfitRecommender(
        garments: [
          g('summer', GarmentType.tshirt, seasons: {Season.summer}),
          g('winter', GarmentType.sweater, seasons: {Season.winter}),
          g('b1', GarmentType.jeans),
        ],
        weather: WeatherKind.hot,
        today: today,
      ).recommend();
      expect(ideas.first.garmentIds, contains('summer'));
    });

    test('las prendas pedidas siempre aparecen', () {
      final ideas = OutfitRecommender(
        garments: [
          g('t1', GarmentType.tshirt),
          g('t2', GarmentType.shirt, favorite: true),
          g('b1', GarmentType.jeans),
        ],
        today: today,
      ).recommend(required: {'t1'});
      expect(ideas.single.garmentIds, ['t1', 'b1']);
    });

    test('reutiliza el nombre de un outfit guardado igual', () {
      final garments = [
        g('t1', GarmentType.tshirt),
        g('b1', GarmentType.jeans),
      ];
      final ideas = OutfitRecommender(
        garments: garments,
        outfits: [
          Outfit(
            id: 'o1',
            name: 'Mi básico',
            garmentIds: const ['b1', 't1'],
            occasion: Occasion.casual,
            origin: OutfitOrigin.user,
            createdAt: DateTime(2026),
          ),
        ],
        today: today,
      ).recommend();
      expect(ideas.single.existingOutfitId, 'o1');
      expect(ideas.single.name, 'Mi básico');
    });
  });

  group('aprende de "me gusta / no me gusta"', () {
    // Dos partes de arriba iguales salvo el id: sin valoraciones empatan.
    final garments = [
      g('tA', GarmentType.tshirt),
      g('tB', GarmentType.tshirt),
      g('b1', GarmentType.jeans, color: GarmentColor.denim),
    ];

    List<String> order(List<OutfitFeedback> feedback) => OutfitRecommender(
      garments: garments,
      feedback: feedback,
      today: today,
    ).recommend().map((i) => i.key).toList();

    final comboA = comboKey(['tA', 'b1']);
    final comboB = comboKey(['tB', 'b1']);

    test('sin valoraciones el orden es estable', () {
      expect(order(const []), [comboA, comboB]);
    });

    test('"me gusta" sube la combinación', () {
      expect(
        order([
          fb(['tB', 'b1'], liked: true),
        ]).first,
        comboB,
      );
    });

    test('"no me gusta" la quita de las ideas', () {
      expect(
        order([
          fb(['tA', 'b1'], liked: false),
        ]),
        [comboB],
      );
    });

    test('lo aprendido se extiende a prendas nuevas por color', () {
      // Le gustó rosa con denim y le disgustó mostaza con denim, en otras
      // prendas. Entre dos camisas nuevas, la rosa debe ir primero.
      final wardrobe = [
        g('oldPink', GarmentType.blouse, color: GarmentColor.pink),
        g('oldMustard', GarmentType.blouse, color: GarmentColor.mustard),
        g('jeans', GarmentType.jeans, color: GarmentColor.denim),
        g('newMustard', GarmentType.shirt, color: GarmentColor.mustard),
        g('newPink', GarmentType.shirt, color: GarmentColor.pink),
      ];
      final ideas = OutfitRecommender(
        garments: wardrobe,
        feedback: [
          fb(['oldPink', 'jeans'], liked: true),
          fb(['oldMustard', 'jeans'], liked: false),
        ],
        today: today,
      ).recommend();
      final ranked = [
        for (final idea in ideas)
          for (final id in idea.garmentIds)
            if (id.startsWith('new')) id,
      ];
      expect(ranked.first, 'newPink');
    });

    test('las estrellas de outfits guardados también cuentan', () {
      final keys = OutfitRecommender(
        garments: garments,
        outfits: [
          Outfit(
            id: 'o',
            name: 'x',
            garmentIds: const ['tB', 'b1'],
            occasion: Occasion.casual,
            origin: OutfitOrigin.user,
            createdAt: DateTime(2026),
            rating: 5,
          ),
        ],
        today: today,
      ).recommend().map((i) => i.key);
      expect(keys.first, comboB);
    });

    test('no repite lo que te pusiste ayer', () {
      final keys = OutfitRecommender(
        garments: garments,
        wears: [
          OutfitWear(
            id: 'w',
            outfitId: 'o',
            day: today.addDays(-1),
            garmentIds: const ['tA', 'b1'],
          ),
        ],
        today: today,
      ).recommend().map((i) => i.key);
      expect(keys.first, comboB);
    });
  });

  test('StylePreferences reduce el peso de una sola señal', () {
    final prefs = StylePreferences.learn(
      garments: [g('a', GarmentType.tshirt), g('b', GarmentType.jeans)],
      feedback: [
        fb(['a', 'b'], liked: true),
      ],
    );
    expect(prefs.garment('a'), 0.5);
    expect(prefs.pair('b', 'a'), 0.5);
    expect(prefs.garment('zzz'), 0);
  });

  test('nombre de una idea generada', () {
    expect(
      suggestionName([g('1', GarmentType.shirt), g('2', GarmentType.jeans)]),
      'Camisa 1 y jean 2',
    );
    expect(
      suggestionName([g('1', GarmentType.dress), g('2', GarmentType.coat)]),
      'Vestido 1 con abrigo 2',
    );
  });
}
