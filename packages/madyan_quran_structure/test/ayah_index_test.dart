import 'package:madyan_quran_structure/madyan_quran_structure.dart';
import 'package:test/test.dart';

void main() {
  test('surahAyahOf inverts absoluteAyah for every ayah', () {
    for (var a = 1; a <= 6236; a++) {
      final (s, y) = surahAyahOf(a);
      expect(absoluteAyah(s, y), a);
    }
  });

  test('absolute ayah index spans the whole Quran', () {
    expect(absoluteAyah(1, 1), 1);
    expect(absoluteAyah(2, 1), 8);
    expect(totalAyahs, 6236);
  });
}
