# madyan_hijri_calendar

Hijri dates in Dart with no online source: Umm al-Qura conversion, Arabic
month names and the day grid a calendar page needs.

## Why the `hijri` package is wrapped rather than used directly

`hijri` implements the Umm al-Qura calendar, which is the calendar most online
prayer-time APIs return, so offline and online dates agree. Its Arabic month
table, however, spells four months without the hamza and calls months 4 and 6
`ربيع الثاني` / `جمادى الثاني`. This package uses `hijri` for conversion only
and keeps one correct Arabic table.

## What it does

- `hijriFromGregorian(date)` returns a `HijriDate` (year, month 1..12, day, and
  `approximate` to say the date came from the device).
- `hijriMonthName(month)` gives the Arabic name, 1..12.
- `hijriMonthStart(anyDay)` finds the first Gregorian day of the Hijri month
  that contains a date.
- `hijriMonthDays(start)` lists the Gregorian dates of that Hijri month
  (29 or 30 of them).
- `hijriWeekColumn(date)` maps a date to its column in a week that starts on
  Saturday: Sat = 0 ... Fri = 6.

Formatting (Arabic-Indic digits, "هـ", the word تقريبي) is left to the caller:
this package carries the calendar, not the copy.

## Use

```dart
final h = hijriFromGregorian(DateTime.now());
final start = hijriMonthStart(DateTime.now());
final days = hijriMonthDays(start);
```

See `example/main.dart` for a runnable sample.
