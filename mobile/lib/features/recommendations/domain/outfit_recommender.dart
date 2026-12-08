import '../../../core/data/annie_catalog.dart';
import '../../outfits/domain/outfit.dart';
import '../../outfits/domain/outfit_calendar.dart';
import '../../wardrobe/domain/garment.dart';
import '../../weather/domain/weather.dart';
import 'outfit_feedback.dart';

/// Estado de ánimo elegido en "Ajustar mi día".
enum Mood {
  calm('Calma'),
  energy('Energía'),
  confident('Confianza'),
  creative('Creatividad'),
  comfy('Comodidad');

  const Mood(this.label);

  final String label;
}

/// Combinación propuesta por el recomendador.
class OutfitSuggestion {
  const OutfitSuggestion({
    required this.garmentIds,
    required this.name,
    required this.occasion,
    required this.score,
    this.existingOutfitId,
  });

  /// Prendas en el orden de las categorías: arriba, abajo, vestido, abrigo,
  /// calzado, accesorios.
  final List<String> garmentIds;
  final String name;
  final Occasion occasion;
  final double score;

  /// Outfit guardado con exactamente estas prendas, si existe.
  final String? existingOutfitId;

  String get key => comboKey(garmentIds);
}

/// Colores que combinan con casi todo; el resto cuenta como color "fuerte".
const neutralColors = {
  GarmentColor.black,
  GarmentColor.white,
  GarmentColor.beige,
  GarmentColor.camel,
  GarmentColor.gray,
  GarmentColor.navy,
  GarmentColor.denim,
};

/// Lo aprendido de las valoraciones del usuario.
///
/// Cada señal suma o resta a las prendas, a los pares de prendas y a los
/// pares de colores que aparecen juntos. Los pares de colores permiten que
/// el gusto se extienda a prendas nuevas que aún no tienen valoraciones.
/// Las puntuaciones se dividen entre (número de señales + 1) para que una
/// sola valoración no domine.
class StylePreferences {
  StylePreferences._(this._garments, this._pairs, this._colorPairs);

  /// Construye las preferencias a partir de:
  /// - "me gusta" (+1) y "no me gusta" (−1) explícitos;
  /// - estrellas de outfits guardados (4–5: +0,5; 1–2: −0,5);
  /// - outfits favoritos (+0,5);
  /// - lo que de verdad te pusiste (+0,2 por registro).
  factory StylePreferences.learn({
    required List<Garment> garments,
    List<OutfitFeedback> feedback = const [],
    List<Outfit> outfits = const [],
    List<OutfitWear> wears = const [],
  }) {
    final byId = {for (final g in garments) g.id: g};
    final garmentAcc = <String, _Acc>{};
    final pairAcc = <String, _Acc>{};
    final colorAcc = <String, _Acc>{};

    void signal(Iterable<String> ids, double value) {
      final present = ids.where(byId.containsKey).toSet().toList()..sort();
      for (final id in present) {
        garmentAcc.putIfAbsent(id, _Acc.new).add(value);
      }
      for (var i = 0; i < present.length; i++) {
        for (var j = i + 1; j < present.length; j++) {
          pairAcc
              .putIfAbsent(_pairKey(present[i], present[j]), _Acc.new)
              .add(value);
          final a = byId[present[i]]!;
          final b = byId[present[j]]!;
          if (a.category == b.category) continue;
          final ca = _primaryColor(a);
          final cb = _primaryColor(b);
          if (ca == null || cb == null) continue;
          colorAcc.putIfAbsent(_colorKey(ca, cb), _Acc.new).add(value);
        }
      }
    }

    for (final entry in feedback) {
      signal(entry.garmentIds, entry.liked ? 1 : -1);
    }
    for (final outfit in outfits) {
      if (outfit.rating >= 4) signal(outfit.garmentIds, 0.5);
      if (outfit.rating > 0 && outfit.rating <= 2) {
        signal(outfit.garmentIds, -0.5);
      }
      if (outfit.favorite) signal(outfit.garmentIds, 0.5);
    }
    for (final wear in wears) {
      signal(wear.garmentIds, 0.2);
    }
    Map<String, double> finish(Map<String, _Acc> acc) => {
      for (final MapEntry(:key, :value) in acc.entries) key: value.score,
    };
    return StylePreferences._(
      finish(garmentAcc),
      finish(pairAcc),
      finish(colorAcc),
    );
  }

  static final empty = StylePreferences._(const {}, const {}, const {});

  final Map<String, double> _garments;
  final Map<String, double> _pairs;
  final Map<String, double> _colorPairs;

  double garment(String id) => _garments[id] ?? 0;

  double pair(String a, String b) => _pairs[_pairKey(a, b)] ?? 0;

  double colors(GarmentColor a, GarmentColor b) =>
      _colorPairs[_colorKey(a, b)] ?? 0;

  static String _pairKey(String a, String b) =>
      a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

  static String _colorKey(GarmentColor a, GarmentColor b) =>
      a.index <= b.index ? '${a.name}|${b.name}' : '${b.name}|${a.name}';
}

class _Acc {
  double sum = 0;
  int count = 0;

  void add(double value) {
    sum += value;
    count++;
  }

  double get score => sum / (count + 1);
}

GarmentColor? _primaryColor(Garment garment) =>
    garment.colors.isEmpty ? null : garment.colors.first;

/// Genera combinaciones con las prendas disponibles y las ordena.
///
/// Reglas fijas (nunca se rompen):
/// - solo prendas disponibles (no en lavandería ni prestadas), salvo las que
///   se pidan expresamente en [required];
/// - un vestido, o una parte de arriba con una de abajo que compartan al
///   menos una ocasión;
/// - calzado si hay alguno; abrigo obligatorio con frío o lluvia (si hay) y
///   nunca con calor; bufanda solo con frío;
/// - una combinación marcada con "no me gusta" no se vuelve a proponer.
///
/// El orden combina: encaje con el clima, armonía de colores, estado de
/// ánimo, prendas favoritas, lo aprendido de las valoraciones
/// ([StylePreferences]) y no repetir lo de los últimos días. Al final se
/// diversifica para que dos ideas seguidas no compartan casi todo.
class OutfitRecommender {
  const OutfitRecommender({
    required this.garments,
    this.weather,
    this.mood,
    this.feedback = const [],
    this.outfits = const [],
    this.wears = const [],
    this.today,
  });

  final List<Garment> garments;
  final WeatherKind? weather;
  final Mood? mood;
  final List<OutfitFeedback> feedback;
  final List<Outfit> outfits;
  final List<OutfitWear> wears;

  /// Día de referencia para no repetir; por defecto, hoy.
  final CalendarDay? today;

  /// Cuántos núcleos (arriba+abajo o vestido) se completan con calzado y
  /// abrigo. Limita el trabajo con armarios grandes.
  static const _maxCores = 40;

  List<OutfitSuggestion> recommend({
    int limit = 12,
    Set<String> required = const {},
  }) {
    final byId = {for (final g in garments) g.id: g};
    final pool = [
      for (final g in garments)
        if (g.isAvailable || required.contains(g.id)) g,
    ];
    final fixed = [for (final id in required) ?byId[id]];
    List<Garment> slot(GarmentCategory category) {
      final pinned = fixed.where((g) => g.category == category).toList();
      if (pinned.isNotEmpty) return pinned.take(1).toList();
      return pool.where((g) => g.category == category).toList();
    }

    final prefs = StylePreferences.learn(
      garments: garments,
      feedback: feedback,
      outfits: outfits,
      wears: wears,
    );
    final disliked = {
      for (final f in feedback)
        if (!f.liked) f.key,
    };
    final liked = {
      for (final f in feedback)
        if (f.liked) f.key,
    };
    final context = _ScoreContext(
      prefs: prefs,
      weather: weather,
      mood: mood,
      liked: liked,
      recentGarments: _recentGarments(),
      recentCombos: _recentCombos(),
    );

    // 1. Núcleos: vestido, o arriba + abajo con alguna ocasión en común.
    final pinnedDress = fixed.any((g) => g.category == GarmentCategory.dresses);
    final pinnedSeparates = fixed.any(
      (g) =>
          g.category == GarmentCategory.tops ||
          g.category == GarmentCategory.bottoms,
    );
    final cores = <List<Garment>>[
      if (!pinnedSeparates)
        for (final dress in slot(GarmentCategory.dresses)) [dress],
      if (!pinnedDress)
        for (final top in slot(GarmentCategory.tops))
          for (final bottom in slot(GarmentCategory.bottoms))
            if (_shareOccasion(top, bottom)) [top, bottom],
    ];
    cores.sort((a, b) => context.score(b).compareTo(context.score(a)));

    // 2. Completar con calzado, abrigo y accesorios.
    final shoes = slot(GarmentCategory.shoes);
    final outerwear = slot(GarmentCategory.outerwear);
    final accessories = slot(GarmentCategory.accessories);
    final pinnedOuter = fixed.any(
      (g) => g.category == GarmentCategory.outerwear,
    );
    final pinnedAccessory = fixed.any(
      (g) => g.category == GarmentCategory.accessories,
    );
    final needsOuter =
        weather == WeatherKind.cold || weather == WeatherKind.rain;
    final scored = <({List<Garment> items, double score})>[];
    for (final core in cores.take(_maxCores)) {
      var items = core;
      items = context.bestWith(items, shoes);
      if (pinnedOuter || needsOuter) {
        items = context.bestWith(items, outerwear);
      }
      if (pinnedAccessory) {
        items = context.bestWith(items, accessories);
      } else if (weather == WeatherKind.cold) {
        final scarves = accessories.where((g) => g.type == GarmentType.scarf);
        items = context.bestWith(items, scarves.toList(), optional: true);
      }
      if (!fixed.every(items.contains)) continue;
      items = [...items]
        ..sort((a, b) => a.category.index.compareTo(b.category.index));
      final key = comboKey(items.map((g) => g.id));
      if (disliked.contains(key)) continue;
      scored.add((items: items, score: context.score(items)));
    }

    // 3. Ordenar y diversificar.
    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return comboKey(a.items.map((g) => g.id))
          .compareTo(comboKey(b.items.map((g) => g.id)));
    });
    final picked = <({List<Garment> items, double score})>[];
    final used = <String, int>{};
    final remaining = [...scored];
    while (picked.length < limit && remaining.isNotEmpty) {
      var bestIndex = 0;
      var bestValue = double.negativeInfinity;
      for (var i = 0; i < remaining.length; i++) {
        final candidate = remaining[i];
        final overlap = candidate.items
            .where((g) => !fixed.contains(g))
            .fold<int>(0, (sum, g) => sum + (used[g.id] ?? 0));
        final value = candidate.score - 0.35 * overlap;
        if (value > bestValue) {
          bestValue = value;
          bestIndex = i;
        }
      }
      final chosen = remaining.removeAt(bestIndex);
      picked.add(chosen);
      for (final g in chosen.items) {
        used[g.id] = (used[g.id] ?? 0) + 1;
      }
    }

    final stored = {
      for (final outfit in outfits) comboKey(outfit.garmentIds): outfit,
    };
    return [
      for (final p in picked)
        () {
          final ids = p.items.map((g) => g.id).toList();
          final existing = stored[comboKey(ids)];
          return OutfitSuggestion(
            garmentIds: ids,
            name: existing?.name ?? suggestionName(p.items),
            occasion: existing?.occasion ?? _occasionFor(p.items),
            score: p.score,
            existingOutfitId: existing?.id,
          );
        }(),
    ];
  }

  Set<String> _recentGarments() {
    final day = today ?? CalendarDay.today();
    return {
      for (final wear in wears)
        if (wear.day.daysUntil(day) case final d when d >= 0 && d <= 2)
          ...wear.garmentIds,
    };
  }

  Set<String> _recentCombos() {
    final day = today ?? CalendarDay.today();
    return {
      for (final wear in wears)
        if (wear.day.daysUntil(day) case final d when d >= 0 && d <= 7)
          comboKey(wear.garmentIds),
    };
  }

  static bool _shareOccasion(Garment a, Garment b) =>
      a.occasions.isEmpty ||
      b.occasions.isEmpty ||
      a.occasions.any(b.occasions.contains);

  static Occasion _occasionFor(List<Garment> items) {
    final core = items.where(
      (g) =>
          g.category == GarmentCategory.tops ||
          g.category == GarmentCategory.bottoms ||
          g.category == GarmentCategory.dresses,
    );
    Set<Occasion>? common;
    for (final g in core) {
      if (g.occasions.isEmpty) continue;
      common = common == null
          ? {...g.occasions}
          : common.intersection(g.occasions);
    }
    if (common == null || common.isEmpty) return Occasion.casual;
    // La ocasión más repetida entre todas las prendas; empate: orden del enum.
    final counts = {
      for (final o in common)
        o: items.where((g) => g.occasions.contains(o)).length,
    };
    final sorted = common.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.index.compareTo(b.index);
      });
    return sorted.first;
  }
}

/// Nombre corto para una idea generada: "Camisa blanca y jean azul".
String suggestionName(List<Garment> items) {
  final main = items.firstWhere(
    (g) =>
        g.category == GarmentCategory.dresses ||
        g.category == GarmentCategory.tops,
    orElse: () => items.first,
  );
  if (main.category == GarmentCategory.dresses) {
    final extra = items.firstWhere(
      (g) => g.category == GarmentCategory.outerwear,
      orElse: () => main,
    );
    return extra == main
        ? main.name
        : '${main.name} con ${_lowerFirst(extra.name)}';
  }
  final bottom = items.firstWhere(
    (g) => g.category == GarmentCategory.bottoms,
    orElse: () => main,
  );
  return bottom == main
      ? main.name
      : '${main.name} y ${_lowerFirst(bottom.name)}';
}

String _lowerFirst(String text) {
  if (text.isEmpty) return text;
  // Respeta siglas y nombres propios ("UNAL", "Levi's" se queda igual si la
  // segunda letra también es mayúscula).
  if (text.length > 1 &&
      text[1].toUpperCase() == text[1] &&
      text[1].toLowerCase() != text[1]) {
    return text;
  }
  return text[0].toLowerCase() + text.substring(1);
}

class _ScoreContext {
  _ScoreContext({
    required this.prefs,
    required this.weather,
    required this.mood,
    required this.liked,
    required this.recentGarments,
    required this.recentCombos,
  });

  final StylePreferences prefs;
  final WeatherKind? weather;
  final Mood? mood;
  final Set<String> liked;
  final Set<String> recentGarments;
  final Set<String> recentCombos;

  static const _comfy = {
    GarmentType.tshirt,
    GarmentType.sweater,
    GarmentType.jeans,
    GarmentType.sneakers,
  };
  static const _confident = {
    GarmentType.blazer,
    GarmentType.shirt,
    GarmentType.boots,
    GarmentType.dress,
  };

  /// Agrega la mejor prenda de [options] a [items]. Si [optional], solo la
  /// agrega cuando mejora la puntuación.
  List<Garment> bestWith(
    List<Garment> items,
    List<Garment> options, {
    bool optional = false,
  }) {
    if (options.isEmpty) return items;
    List<Garment>? best;
    var bestScore = optional ? score(items) : double.negativeInfinity;
    for (final option in options) {
      if (items.contains(option)) continue;
      final candidate = [...items, option];
      final value = score(candidate);
      if (value > bestScore) {
        bestScore = value;
        best = candidate;
      }
    }
    return best ?? items;
  }

  double score(List<Garment> items) {
    if (items.isEmpty) return 0;
    var total = 0.0;

    // Clima: proporción de prendas de temporada adecuada.
    final seasons = weather?.seasons;
    if (seasons != null) {
      var fit = 0.0;
      for (final g in items) {
        if (g.seasons.isEmpty) continue;
        fit += g.seasons.any(seasons.contains) ? 1 : -1.5;
      }
      total += 1.5 * fit / items.length;
    }

    // Colores: como mucho un color fuerte es lo más fácil de combinar.
    final bold = {
      for (final g in items)
        if (_primaryColor(g) case final c? when !neutralColors.contains(c)) c,
    };
    total += switch (bold.length) {
      0 => 0.5,
      1 => 1.0,
      2 => 0.0,
      _ => -1.5,
    };

    // Estado de ánimo.
    switch (mood) {
      case Mood.calm:
        if (bold.isEmpty) total += 0.5;
      case Mood.energy:
      case Mood.creative:
        if (bold.isNotEmpty) total += 0.5;
      case Mood.comfy:
        total +=
            0.6 *
            items.where((g) => _comfy.contains(g.type)).length /
            items.length;
      case Mood.confident:
        total +=
            0.6 *
            items.where((g) => _confident.contains(g.type)).length /
            items.length;
      case null:
        break;
    }

    // Prendas favoritas.
    total += 0.3 * items.where((g) => g.favorite).length / items.length;

    // Lo aprendido de las valoraciones.
    var garmentPref = 0.0;
    for (final g in items) {
      garmentPref += prefs.garment(g.id);
    }
    total += 1.5 * garmentPref / items.length;
    var pairPref = 0.0;
    var colorPref = 0.0;
    var pairs = 0;
    var colorPairs = 0;
    for (var i = 0; i < items.length; i++) {
      for (var j = i + 1; j < items.length; j++) {
        pairPref += prefs.pair(items[i].id, items[j].id);
        pairs++;
        if (items[i].category == items[j].category) continue;
        final ca = _primaryColor(items[i]);
        final cb = _primaryColor(items[j]);
        if (ca == null || cb == null) continue;
        colorPref += prefs.colors(ca, cb);
        colorPairs++;
      }
    }
    if (pairs > 0) total += 2.0 * pairPref / pairs;
    if (colorPairs > 0) total += 1.0 * colorPref / colorPairs;

    final key = comboKey(items.map((g) => g.id));
    if (liked.contains(key)) total += 1.5;

    // No repetir: prendas de los últimos 2 días y combinaciones de la semana.
    total -= 0.4 * items.where((g) => recentGarments.contains(g.id)).length;
    if (recentCombos.contains(key)) total -= 1.0;

    return total;
  }
}
