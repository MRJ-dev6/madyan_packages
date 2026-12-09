import 'package:madyan_hijri_calendar/madyan_hijri_calendar.dart';

void main() {
  final today = DateTime(2026, 11, 29);
  final h = hijriFromGregorian(today);
  print('${h.day} ${hijriMonthName(h.month)} ${h.year} هـ');

  final start = hijriMonthStart(today);
  final days = hijriMonthDays(start);
  print('month starts ${start.toIso8601String()}, ${days.length} days, '
      'first cell column ${hijriWeekColumn(days.first)}');
}
