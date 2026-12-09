import 'package:madyan_quran_structure/madyan_quran_structure.dart';
import 'package:test/test.dart';

void main() {
  test('114 surahs whose ayah counts add up to 6236', () {
    expect(kSurahMetadata.length, 114);
    expect(kSurahMetadata.first.nameArabic, 'الفاتحة');
    expect(kSurahMetadata.first.ayahCount, 7);
    expect(kSurahMetadata.last.nameArabic, 'الناس');
    var sum = 0;
    for (final s in kSurahMetadata) {
      sum += s.ayahCount;
      expect(s.revelationPlace, anyOf(kMakki, kMadani));
    }
    expect(sum, 6236);
  });

  test('30 juz starts, in order, anchored at known points', () {
    expect(kJuzStarts.length, 30);
    expect(kJuzStarts.first, (1, 1));
    expect(kJuzStarts[1], (2, 142));
    expect(kJuzStarts[29], (78, 1));
    for (var i = 1; i < 30; i++) {
      final a = kJuzStarts[i - 1], b = kJuzStarts[i];
      expect(b.$1 > a.$1 || (b.$1 == a.$1 && b.$2 > a.$2), isTrue);
    }
  });
}
