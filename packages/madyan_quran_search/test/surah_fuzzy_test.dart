import 'package:test/test.dart';
import 'package:madyan_quran_structure/madyan_quran_structure.dart';
import 'package:madyan_quran_search/madyan_quran_search.dart';

Surah s(int n, String ar, String en) => Surah(
  number: n,
  nameArabic: ar,
  nameEnglish: en,
  revelationPlace: 'مكية',
  ayahs: const [],
  juzStart: 1,
);

void main() {
  final all = [
    s(1, 'الفاتحة', 'Al-Fatiha'),
    s(2, 'البقرة', 'Al-Baqarah'),
    s(3, 'آل عمران', 'Ali Imran'),
    s(18, 'الكهف', 'Al-Kahf'),
    s(55, 'الرحمن', 'Ar-Rahman'),
    s(112, 'الإخلاص', 'Al-Ikhlas'),
    s(36, 'يس', 'Ya-Sin'),
    s(67, 'الملك', 'Al-Mulk'),
  ];
  List<int> r(String q) => [for (final x in fuzzySurahs(all, q)) x.number];
  test('folds forms and finds typos', () {
    expect(r('البقره').first, 2);
    expect(r('سورة الكهف').first, 18);
    expect(r('الاخلاص').first, 112);
    expect(r('اخلاص').first, 112);
    expect(r('الفاتحه').first, 1);
    expect(r('الفتحة').first, 1);
    expect(r('الرحمان').first, 55);
    expect(r('ال عمران').first, 3);
    expect(r('الكحف'), isNotEmpty);
    expect(r('رحمن').first, 55);
    expect(r('55').first, 55);
    expect(r('bakara').first, 2);
    expect(r('zzzzzz'), isEmpty);
  });
}
