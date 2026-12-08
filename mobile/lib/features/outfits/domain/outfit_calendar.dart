/// Día del calendario sin hora ni zona horaria (`YYYY-MM-DD`).
///
/// Los registros diarios ("me lo puse hoy", "planear mañana") pertenecen a un
/// día local del usuario, no a un instante; por eso no se usan `DateTime`.
class CalendarDay implements Comparable<CalendarDay> {
  const CalendarDay(this.year, this.month, this.day);

  factory CalendarDay.fromDateTime(DateTime value) =>
      CalendarDay(value.year, value.month, value.day);

  factory CalendarDay.today() => CalendarDay.fromDateTime(DateTime.now());

  factory CalendarDay.parse(String value) {
    final parts = value.split('-');
    if (parts.length != 3) {
      throw FormatException('Fecha inválida: $value');
    }
    return CalendarDay(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  final int year;
  final int month;
  final int day;

  DateTime toDateTime() => DateTime(year, month, day);

  CalendarDay addDays(int days) =>
      CalendarDay.fromDateTime(DateTime(year, month, day + days));

  int daysUntil(CalendarDay other) => DateTime.utc(
    other.year,
    other.month,
    other.day,
  ).difference(DateTime.utc(year, month, day)).inDays;

  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(CalendarDay other) => toIso().compareTo(other.toIso());

  @override
  bool operator ==(Object other) =>
      other is CalendarDay &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}

/// Registro de que el usuario se puso un outfit en un día.
class OutfitWear {
  const OutfitWear({
    required this.id,
    required this.outfitId,
    required this.day,
    this.garmentIds = const [],
  });

  final String id;
  final String outfitId;
  final CalendarDay day;

  /// Prendas que tenía el outfit ese día (copia; no cambia al editarlo).
  final List<String> garmentIds;
}

/// Outfit planeado para un día (como máximo uno por día).
class OutfitPlan {
  const OutfitPlan({required this.day, required this.outfitId});

  final CalendarDay day;
  final String outfitId;
}
