import 'package:madyan_hijri_calendar/madyan_hijri_calendar.dart';
import 'package:test/test.dart';

/// Ties the offline Hijri conversion to the calendar the app's online source
/// uses, so the two can never drift apart again.
///
/// Expected values were read from the AlAdhan API (`/v1/gToH/<dd-mm-yyyy>`),
/// whose `hijri.method` is `HJCoSA` (the Saudi Umm al-Qura calendar).
void main() {
  test('offline conversion matches AlAdhan (Umm al-Qura) samples', () {
    const samples = {
      // 2026-06-16 -> 01-01-1448 (start of Muharram)
      '2026-06-16': [1448, 1, 1],
      '2026-06-17': [1448, 1, 2],
      // 2026-02-15 -> 27 Sha'ban 1447
      '2026-02-15': [1447, 8, 27],
    };
    samples.forEach((iso, want) {
      final h = hijriFromGregorian(DateTime.parse(iso));
      expect([h.year, h.month, h.day], want, reason: iso);
    });
  });

  test('month names are the correct spellings', () {
    expect(hijriMonthName(1), 'محرم');
    expect(hijriMonthName(4), 'ربيع الآخرة');
    expect(hijriMonthName(9), contains('رمضان'));
    expect(hijriMonthName(12), 'ذو الحجة');
  });

  test('offline dates stay labelled approximate', () {
    final h = hijriFromGregorian(DateTime(2026, 6, 16));
    expect(h.approximate, isTrue);
  });
}
