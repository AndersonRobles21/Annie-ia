/// "Me gusta" o "no me gusta" sobre una combinación de prendas.
///
/// La valoración pertenece a la combinación (el conjunto de prendas), no a un
/// outfit guardado: así sirve también para las ideas generadas que nunca se
/// guardaron, y no se pierde si el outfit se borra o se renombra.
class OutfitFeedback {
  OutfitFeedback({
    required Iterable<String> garmentIds,
    required this.liked,
    required this.updatedAt,
  }) : garmentIds = (garmentIds.toSet().toList()..sort());

  /// Ids de las prendas, sin repetir y ordenados.
  final List<String> garmentIds;
  final bool liked;
  final DateTime updatedAt;

  /// Clave estable de la combinación (independiente del orden de las prendas).
  String get key => comboKey(garmentIds);
}

/// Clave de una combinación: ids ordenados y separados por comas.
String comboKey(Iterable<String> garmentIds) =>
    (garmentIds.toSet().toList()..sort()).join(',');
