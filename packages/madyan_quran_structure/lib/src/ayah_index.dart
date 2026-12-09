import 'surah_metadata.dart';

/// Absolute ayah position (1..6236) from a (surah, ayah) pair.
int absoluteAyah(int surah, int ayah) {
  var n = 0;
  for (var i = 0; i < surah - 1; i++) {
    n += kSurahMetadata[i].ayahCount;
  }
  return n + ayah;
}

int get totalAyahs => absoluteAyah(114, kSurahMetadata[113].ayahCount);

/// (surah, ayah) from an absolute ayah position (1..6236).
(int, int) surahAyahOf(int abs) {
  var left = abs;
  for (var i = 0; i < 114; i++) {
    final c = kSurahMetadata[i].ayahCount;
    if (left <= c) return (i + 1, left);
    left -= c;
  }
  return (114, kSurahMetadata[113].ayahCount);
}
