# madyan_arabic_normalize

Arabic text as a search key, with the original kept intact for display.

Uthmani text carries tashkeel, Quranic annotation marks and dagger alefs, so a
plain `contains` misses what a reader types. This package builds a comparison
key for both sides and then maps the match back to offsets in the untouched
text, which is what a search page needs in order to highlight.

## What it does

- `normalizeArabic(text)` strips tashkeel (`U+064B..U+065F`), Quranic
  annotation marks (`U+06D6..U+06ED`), superscript alef, tatweel and the
  waqf marks, folds `ى`→`ي` and `ة`→`ه`, and drops every alef form from the key.
  Alefs are dropped on both sides on purpose: Uthmani writes many long-a sounds
  as a dagger alef (`العالمين`), which a reader types with a plain alef.
- `matchRanges(original, key)` returns `(start, end)` UTF-16 ranges in the
  original text, marks included, so a highlight covers the whole decorated word.
- `parseAyahRef('٢:٢٥٥')` reads an ayah reference written with Arabic-Indic
  digits, `2:255` or `2/255`, and returns `(surah, ayah)`. Range checking is the
  caller's job, because this package does not know how many ayahs a surah has.

Displayed text is never modified. This package only builds keys and finds
offsets.

## Digits and dates

```dart
toArabicDigits(2026);            // ٢٠٢٦
toArabicDigitsIn('14:05');       // ١٤:٠٥
toWesternDigits('٦٠٤');          // 604  (Arabic-Indic and Persian both)
```

```dart
await initArabicDates();         // once, before the first date format
timeArabic(779);                 // ١٢:٥٩ م
gregorianArabic(DateTime.now()); // ٩ ديسمبر ٢٠٢٦م
weekdayArabic(DateTime.now());   // الأربعاء
```

`intl` owns the Arabic month and weekday names, so an app stops keeping its own
tables. `initArabicDates()` must run once before the first formatting call,
otherwise `intl` throws.

## Use

```dart
final key = normalizeArabic(query);
for (final (from, to) in matchRanges(ayahText, key)) {
  // highlight ayahText.substring(from, to)
}
```

See `example/main.dart` for a runnable sample.
