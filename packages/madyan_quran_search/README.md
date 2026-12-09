# madyan_quran_search

Arabic-aware search scoring for Quran and Islamic text: how well a piece of
text answers a query, and where the match starts so a page can highlight it.

## Scoring

`relevance(normalizedText, words)` returns 0 when the text does not answer the
query at all, and a higher number the better it does:

- every query word must occur at the **start of a word**, after an optional
  Arabic proclitic (و ف ب ل ك, with or without ال), so بالصلاة matches الصلاة
  but مصلاة does not match صلاة;
- the exact phrase scores most (+100), then words in query order (+20), then
  words that sit close together (up to +30).

`queryWords(query)` builds the word list with the same folding used on the
text, and drops one-letter words because they match everything.

## Two keys, on purpose

- `normalizeArabic` from `madyan_arabic_normalize` drops alefs, which is right
  for Uthmani text (a long-a sound is often written as a dagger alef).
- `normStrict` keeps alefs and folds only marks and hamza shapes, for modern
  spelling in tafsir and books, so الربا (usury) never matches الرب (the Lord).
  Strict mode also closes the word ending, so الربا does not match الرباعية.

## Snippets

`hitOffset(originalText, words)` returns the offset of the first query word in
the untouched text (marks and all), because folding shifts positions. Use it to
cut a snippet or start a highlight.

## Surah names

`surahKey` folds a surah name or a typed query the same way, dropping a leading
"سورة" and "ال". `fuzzySurahs(surahs, query)` ranks matches: exact, prefix,
substring, then small edit distances (`editDistance`), and also matches the
surah number and the English name.

See `example/main.dart` for a runnable sample.
