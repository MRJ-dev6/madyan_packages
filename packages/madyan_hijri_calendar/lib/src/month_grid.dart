import 'conversion.dart';

/// First Gregorian day of the Hijri month that contains [anyDay].
DateTime hijriMonthStart(DateTime anyDay) {
  var d = DateTime(anyDay.year, anyDay.month, anyDay.day);
  while (hijriFromGregorian(d).day != 1) {
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return d;
}

/// The days of the Hijri month starting at [start], one Gregorian date each.
/// A Hijri month is 29 or 30 days.
List<DateTime> hijriMonthDays(DateTime start) {
  final month = hijriFromGregorian(start).month;
  final out = <DateTime>[];
  var d = start;
  while (hijriFromGregorian(d).month == month) {
    out.add(d);
    d = DateTime(d.year, d.month, d.day + 1);
  }
  return out;
}

/// Column of [d] in a week that starts on Saturday: Sat=0 ... Fri=6.
/// `DateTime.saturday` is 6 and `DateTime.friday` is 5, so one shift covers it.
int hijriWeekColumn(DateTime d) => (d.weekday + 1) % 7;
