import 'package:madyan_quran_structure/madyan_quran_structure.dart';

void main() {
  print('surahs: ${kSurahMetadata.length}, ayahs: $totalAyahs');
  final abs = absoluteAyah(18, 10);
  print('18:10 is absolute $abs, back to $surahAyahOf(abs)');
  final kahf = kSurahMetadata[17];
  print('${kahf.nameArabic}: ${kahf.ayahCount} ayahs, ${kahf.revelationPlace}');
  print('juz 30 starts at ${kJuzStarts[29]}');
}
