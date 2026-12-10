// ignore_for_file: avoid_print
// A console example: printing the result is the whole point.

import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';

void main() {
  const ayah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
  final key = normalizeArabic('الرحمن');
  print('key: $key');
  for (final (from, to) in matchRanges(ayah, key)) {
    print('match: ${ayah.substring(from, to)}');
  }
  print(parseAyahRef('٢:٢٥٥'));
  print(toArabicDigitsIn('14:05'));
}
