import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';

void main() {
  const ayah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
  final key = normalizeArabic('الرحمن');
  print('key: $key');
  for (final (from, to) in matchRanges(ayah, key)) {
    print('match: ${ayah.substring(from, to)}');
  }
  print(parseAyahRef('٢:٢٥٥'));
}
