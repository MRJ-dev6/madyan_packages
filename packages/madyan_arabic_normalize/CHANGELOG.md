## 0.2.0

- Added `toArabicDigits`, `toArabicDigitsIn` and `toWesternDigits`: Arabic-Indic
  formatting both ways, and Persian digits accepted on input.
- Added `initArabicDates`, `timeArabic`, `gregorianArabic` and `weekdayArabic`:
  Arabic date and time text through `intl`, so callers stop carrying their own
  month and weekday tables.
- Adds a dependency on `intl`. Existing exports are unchanged, so 0.1.0 callers
  can move up without edits.

## 0.1.0

- First release: `normalizeArabic`, `matchRanges`, `parseAyahRef`.
