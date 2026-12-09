import 'package:hijri/hijri_calendar.dart';

import 'hijri_date.dart';

/// Hijri date for a Gregorian [date], offline.
///
/// Uses the `hijri` package, which implements the **Umm al-Qura** calendar:
/// the same calendar AlAdhan returns online, so a date does not jump by a day
/// when the network comes back.
// * Replaced a hand-written tabular algorithm after a full-year comparison:
// * the two disagreed on 199 of 365 days in 2026 (55%).
HijriDate hijriFromGregorian(DateTime date) {
  final h = HijriCalendar.fromDate(date);
  return HijriDate(year: h.hYear, month: h.hMonth, day: h.hDay);
}
