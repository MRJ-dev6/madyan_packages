import 'package:madyan_hijri_calendar/madyan_hijri_calendar.dart';
import 'package:test/test.dart';

void main() {
  test('hijri conversion is close to AlAdhan for a known date', () {
    // AlAdhan (Umm al-Qura style) gave 19 Jumada II 1448 for 29 Nov 2026.
    final h = hijriFromGregorian(DateTime(2026, 11, 29));
    expect(h.year, 1448);
    expect(h.month, 6);
    expect((h.day - 19).abs() <= 1, true);
  });

  test('hijri month has 29 or 30 days and starts on day 1', () {
    var d = DateTime(2026, 1, 1);
    for (var i = 0; i < 14; i++) {
      final start = hijriMonthStart(d);
      final days = hijriMonthDays(start);
      expect(days.length, inInclusiveRange(29, 30));
      expect(hijriFromGregorian(days.first).day, 1);
      d = DateTime(start.year, start.month, start.day + 31);
    }
  });

  test('the week starts on Saturday', () {
    expect(hijriWeekColumn(DateTime(2026, 1, 3)), 0); // Saturday
    expect(hijriWeekColumn(DateTime(2026, 1, 9)), 6); // Friday
  });
}
