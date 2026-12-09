import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';
import 'package:test/test.dart';

void main() {
  test('match ranges point into the original text, tashkeel kept', () {
    const t = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ';
    final r = matchRanges(t, normalizeArabic('الرحمن'));
    expect(r.length, 1);
    expect(
      normalizeArabic(t.substring(r.first.$1, r.first.$2)),
      normalizeArabic('الرحمن'),
    );
    expect(t.substring(r.first.$1, r.first.$2).contains('َّ'), isTrue);
    expect(matchRanges(t, normalizeArabic('xyz')), isEmpty);
  });

  test('an empty key matches nothing', () {
    expect(matchRanges('بسم الله', ''), isEmpty);
  });

  test('normalizeArabic strips tashkeel and folds letter forms', () {
    expect(normalizeArabic('إِنَّمَا الْأَعْمَالُ'), normalizeArabic('انما الاعمال'));
    expect(normalizeArabic('رَحْمَةٌ'), 'رحمه');
    expect(normalizeArabic('ٱلْعَـٰلَمِينَ'), normalizeArabic('العالمين'));
  });

  test('ayah reference parsing', () {
    expect(parseAyahRef('2:255'), (2, 255));
    expect(parseAyahRef('٢:٢٥٥'), (2, 255));
    expect(parseAyahRef('18 / 10'), (18, 10));
    expect(parseAyahRef('الفاتحة'), isNull);
    expect(parseAyahRef('255'), isNull);
  });
}
