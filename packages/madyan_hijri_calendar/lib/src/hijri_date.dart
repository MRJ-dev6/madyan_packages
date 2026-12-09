/// A Hijri (Islamic) calendar date. [month] is 1..12.
class HijriDate {
  const HijriDate({
    required this.year,
    required this.month,
    required this.day,

    /// True when the date came from the device's own conversion, false when
    /// an online source supplied it.
    this.approximate = true,
  });

  final int year;
  final int month;
  final int day;
  final bool approximate;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day &&
      other.approximate == approximate;

  @override
  int get hashCode => Object.hash(year, month, day, approximate);

  @override
  String toString() => 'HijriDate($year-$month-$day, approximate: $approximate)';
}
