import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';
import 'package:test/test.dart';

/// Locks the intl-based formatting to the exact strings the app's hand-written
/// formatters produced, so callers see no change when they move to the package.
void main() {
  setUpAll(() async {
    await initArabicDates();
  });

  test('time text uses the Arabic meridiem', () {
    const want = {
      0: '١٢:٠٠ ص',
      1: '١٢:٠١ ص',
      59: '١٢:٥٩ ص',
      60: '١:٠٠ ص',
      719: '١١:٥٩ ص',
      720: '١٢:٠٠ م',
      735: '١٢:١٥ م',
      1439: '١١:٥٩ م',
    };
    want.forEach((minutes, expected) {
      expect(timeArabic(minutes), expected, reason: 'minutes $minutes');
    });
  });

  test('Gregorian date line carries the م suffix', () {
    const want = {
      '2026-01-01': '١ يناير ٢٠٢٦م',
      '2026-02-28': '٢٨ فبراير ٢٠٢٦م',
      '2026-06-15': '١٥ يونيو ٢٠٢٦م',
      '2026-12-31': '٣١ ديسمبر ٢٠٢٦م',
      '2000-02-29': '٢٩ فبراير ٢٠٠٠م',
    };
    want.forEach((date, expected) {
      expect(gregorianArabic(DateTime.parse(date)), expected, reason: date);
    });
  });

  test('weekday comes out in Arabic', () {
    expect(weekdayArabic(DateTime(2026, 12, 10)), 'الخميس');
    expect(weekdayArabic(DateTime(2026, 12, 11)), 'الجمعة');
  });
}
