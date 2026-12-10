# madyan_packages

Small, focused Dart packages extracted from MADYAN, the Arabic-first Quran and
worship desktop app. Each package is standalone, has its own README, tests and
example, and is published separately on pub.dev.

| Package | Version | What it does |
| --- | --- | --- |
| [madyan_arabic_normalize](packages/madyan_arabic_normalize) | **0.2.0** | Comparison keys for Arabic text: strips tashkeel and Quranic marks, folds letter variants, maps a match back to the untouched original for highlighting, and formats Arabic-Indic digits and Arabic dates. |
| [madyan_connectivity](packages/madyan_connectivity) | **0.1.0** | Online or offline, decided by a real request to a host you pass in, with the `connectivity_plus` failure that Linux throws at startup contained. |
| [madyan_hijri_calendar](packages/madyan_hijri_calendar) | 0.1.0 | Umm al-Qura Hijri dates from a Gregorian date, correct Arabic month names, and the day grid of a Hijri month. |
| [madyan_notifications](packages/madyan_notifications) | 0.1.0 | In-app notification centre for Flutter: unread badge, read state, list screen, and a Supabase REST source with a claim-on-open step. |
| [madyan_qf_client](packages/madyan_qf_client) | 0.1.0 | Quran Foundation tafsir and translation lookups: proxy-then-direct routing, a 24-hour cache that never outlives six days, and plain-text cleanup of the markup. |
| [madyan_quran_search](packages/madyan_quran_search) | **0.1.1** | Arabic-aware search scoring: word and phrase relevance after folding, proclitic handling, strict mode for modern spelling, snippet offsets, and forgiving surah-name matching. |
| [madyan_quran_structure](packages/madyan_quran_structure) | 0.1.0 | The 114 surahs, the 30 juz, hizb quarters, the 604 pages of the Madinah mushaf, and absolute ayah numbering. |
| [madyan_status_banner](packages/madyan_status_banner) | 0.1.0 | A banner that opens, folds into a corner chip after a few seconds, reopens on tap, and never reopens by itself. |
| [madyan_theme_reveal](packages/madyan_theme_reveal) | **0.1.0** | The theme switch opens as a circle from the control the user touched, with the old screen captured once so scroll positions and open dialogs survive. |

Bold versions changed in the latest round: `madyan_arabic_normalize` 0.2.0 adds
Arabic-Indic digits and Arabic dates, `madyan_quran_search` 0.1.1 widens its
`madyan_arabic_normalize` constraint to `>=0.1.0 <0.3.0`, and
`madyan_connectivity` and `madyan_theme_reveal` are new.

## Work on a package

```bash
cd packages/<name>
dart pub get
dart analyze
dart test
dart pub publish --dry-run
```

`madyan_status_banner` has no `analysis_options.yaml` yet, so `dart analyze`
there runs with the default rule set. The other eight use `flutter_lints`.

## License

MIT. See [LICENSE](LICENSE).
