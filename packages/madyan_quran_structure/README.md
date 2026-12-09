# madyan_quran_structure

The Quran's structure in Dart, with no Flutter and no assets: the 114 surahs,
the 30 juz, hizb quarters, the 604 pages of the Madinah mushaf, and absolute
ayah numbering (1..6236).

## What it gives you

- `kSurahMetadata`: one `SurahMeta` per surah, with the Arabic name, the
  English transliteration, the revelation place (`kMakki` / `kMadani`) and the
  ayah count in Hafs counting (matching Tanzil v1.1). The counts add up to 6236.
- `kJuzStarts`: the 30 juz as `(surah, ayah)` pairs, in order.
- `absoluteAyah(surah, ayah)`, `surahAyahOf(abs)` and `totalAyahs`: one flat
  numbering for the whole mushaf and back.
- `QuranStructure.parse(xml)`: reads Tanzil's `quran-data.xml` and answers
  `pageOf`, `juzOf`, `quarterOf`, `hizbOf`, `quarterInHizb`, `pageFirst` and
  `pageLast` for an absolute ayah number.
- `Ayah`, `Surah`, `AyahReference`: plain model classes. `Surah` equality is by
  surah number only, on purpose (see the note in `src/models.dart`).

Reading the XML is the caller's job, so this package never touches an asset
bundle: the app loads its bundled file and passes the string in.

## Use

```dart
final structure = QuranStructure.parse(
  File('assets/quran/quran-data.xml').readAsStringSync(),
);
final page = structure.pageOf(absoluteAyah(18, 10));
```

See `example/main.dart` for a runnable sample.
