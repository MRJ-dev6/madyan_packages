import 'package:madyan_quran_structure/madyan_quran_structure.dart';
import 'package:test/test.dart';

Surah s(int n, {String ar = 'س', String en = 'S', int ayahs = 0}) => Surah(
  number: n,
  nameArabic: ar,
  nameEnglish: en,
  revelationPlace: kMakki,
  ayahs: [
    for (var i = 1; i <= ayahs; i++)
      Ayah(surahNumber: n, ayahNumber: i, text: 't$i'),
  ],
  juzStart: 1,
);

/// Surah equality is by NUMBER ONLY, on purpose: a player or a screen gates
/// work on `surah == otherSurah` and must keep treating two loads of the same
/// surah as the same surah even when the loaded data differs.
void main() {
  test('same number is equal even with different data', () {
    expect(s(2, ar: 'البقرة', ayahs: 5), s(2, ar: 'x', en: 'y', ayahs: 1));
    expect(s(2, ayahs: 5).hashCode, s(2, ar: 'x', en: 'y', ayahs: 1).hashCode);
  });

  test('different numbers are not equal', () {
    expect(s(2), isNot(s(3)));
  });

  test('media gate: reloading the same surah stays a no-op', () {
    var surah = s(18, ar: 'الكهف', ayahs: 110);
    Surah? lastSurah;
    var pushes = 0;
    void push(Surah next) {
      if (next == lastSurah) return;
      pushes++;
      lastSurah = next;
    }

    push(surah);
    surah = s(18, ar: 'الكهف', ayahs: 110);
    push(surah);
    expect(pushes, 1);
    push(s(19));
    expect(pushes, 2);
  });

  test('recitations screen gate: same surah number does not reload', () {
    final loaded = s(36);
    expect(loaded == s(36, ar: 'يس'), isTrue);
    expect(loaded == s(37), isFalse);
  });

  test('ayah and ayah reference are value types', () {
    expect(
      const Ayah(surahNumber: 2, ayahNumber: 255, text: 'x'),
      const Ayah(surahNumber: 2, ayahNumber: 255, text: 'x'),
    );
    const ref = AyahReference(surahNumber: 2, ayahNumber: 255);
    expect(AyahReference.tryParse(ref.encode()), ref);
    expect(AyahReference.tryParse('nope'), isNull);
  });

  test('basmala is shown above every surah except 1 and 9', () {
    expect(s(1).showsBasmala, isFalse);
    expect(s(9).showsBasmala, isFalse);
    expect(s(2).showsBasmala, isTrue);
    expect(Surah.basmala, isNotEmpty);
    expect(s(2, ayahs: 3).ayahCount, 3);
  });
}
