/// A single ayah of the Quran.
class Ayah {
  const Ayah({
    required this.surahNumber,
    required this.ayahNumber,

    /// Uthmani text exactly as distributed by Tanzil.
    required this.text,
  });

  final int surahNumber;
  final int ayahNumber;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is Ayah &&
      other.surahNumber == surahNumber &&
      other.ayahNumber == ayahNumber &&
      other.text == text;

  @override
  int get hashCode => Object.hash(surahNumber, ayahNumber, text);

  @override
  String toString() => 'Ayah($surahNumber:$ayahNumber)';
}

/// A surah with its metadata and ayahs.
///
// ! Equality is by surah NUMBER only, on purpose. A player or a screen that
// ! gates work on `surah == otherSurah` must keep treating two loads of the
// ! same surah as the same surah even when the loaded data differs. Making this
// ! a full value comparison changes that behaviour.
class Surah {
  const Surah({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,

    /// [kMakki] or [kMadani].
    required this.revelationPlace,
    required this.ayahs,

    /// Juz in which this surah starts (1-30).
    required this.juzStart,
  });

  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String revelationPlace;
  final List<Ayah> ayahs;
  final int juzStart;

  int get ayahCount => ayahs.length;

  /// Whether a basmala is shown above the surah (all except 1 and 9;
  /// surah 1's basmala is its first ayah).
  bool get showsBasmala => number != 1 && number != 9;

  static const String basmala =
      '\u0628\u0650\u0633\u0652\u0645\u0650 \u0671\u0644\u0644\u0651\u064E\u0647\u0650 \u0671\u0644\u0631\u0651\u064E\u062D\u0652\u0645\u064E\u0670\u0646\u0650 \u0671\u0644\u0631\u0651\u064E\u062D\u0650\u064A\u0645\u0650';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Surah && other.number == number);

  @override
  int get hashCode => number.hashCode;

  @override
  String toString() => 'Surah($number, $nameArabic)';
}

/// A reference to one ayah, used for bookmarks and a last reading position.
class AyahReference {
  const AyahReference({required this.surahNumber, required this.ayahNumber});

  final int surahNumber;
  final int ayahNumber;

  String encode() => '$surahNumber:$ayahNumber';

  static AyahReference? tryParse(String? raw) {
    if (raw == null) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    if (s == null || a == null) return null;
    return AyahReference(surahNumber: s, ayahNumber: a);
  }

  @override
  bool operator ==(Object other) =>
      other is AyahReference &&
      other.surahNumber == surahNumber &&
      other.ayahNumber == ayahNumber;

  @override
  int get hashCode => Object.hash(surahNumber, ayahNumber);

  @override
  String toString() => 'AyahReference($surahNumber:$ayahNumber)';
}
