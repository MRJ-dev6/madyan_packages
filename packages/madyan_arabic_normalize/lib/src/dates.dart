import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'digits.dart';

/// * Single authority for Arabic date and time text.
///
/// Callers used to carry their own month and weekday name tables. `intl` owns
/// them now, so there is one place to fix if a name is wrong.
// !
// ! `initializeDateFormatting('ar')` must run once before the first
// ! `DateFormat(..., 'ar')` call, otherwise intl throws. Await [initArabicDates]
// ! at startup, or in `setUpAll` of a test.
Future<void> initArabicDates() => initializeDateFormatting('ar');

/// 12-hour clock with the Arabic meridiem: 779 -> ١٢:٥٩ م
String timeArabic(int minutes) {
  // ? Pinned to an arbitrary date: only the clock fields are formatted.
  final d = DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60);
  return toArabicDigitsIn(DateFormat('h:mm a', 'ar').format(d));
}

/// Gregorian date with the م suffix: ٥ ديسمبر ٢٠٢٦م
String gregorianArabic(DateTime d) =>
    '${toArabicDigitsIn(DateFormat('d MMMM y', 'ar').format(d))}م';

/// Weekday name only: الخميس
String weekdayArabic(DateTime d) => DateFormat('EEEE', 'ar').format(d);
