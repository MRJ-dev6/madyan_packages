# madyan_packages

Small, focused Dart packages extracted from MADYAN, the Arabic-first Quran and
worship desktop app. Each package is standalone, has its own README, tests and
example, and is published separately on pub.dev.

This handoff carries **four** package directories. The other seven in this repo
(`madyan_hijri_calendar`, `madyan_notifications`, `madyan_qf_client`,
`madyan_quran_structure`, `madyan_status_banner` and the unchanged parts of the
two below) are not touched.

## Publish these, in this order

| # | Package | Version | What changed |
| --- | --- | --- | --- |
| 1 | [madyan_arabic_normalize](packages/madyan_arabic_normalize) | **0.2.0** | Adds Arabic-Indic digits both ways (`toArabicDigits`, `toArabicDigitsIn`, `toWesternDigits`) and Arabic dates and times through `intl` (`initArabicDates`, `timeArabic`, `gregorianArabic`, `weekdayArabic`). Adds an `intl` dependency. Nothing removed; 0.1.0 callers move up without edits. |
| 2 | [madyan_quran_search](packages/madyan_quran_search) | **0.1.1** | Only the `madyan_arabic_normalize` constraint, widened from `^0.1.0` to `>=0.1.0 <0.3.0`. No code change. Without this, an app cannot hold `madyan_arabic_normalize` 0.2.0 next to this package: `^0.1.0` and `^0.2.0` do not overlap below 1.0. |
| 3 | [madyan_connectivity](packages/madyan_connectivity) | **0.1.0** | New. Online/offline decided by a real request to a host you pass in (`probeUri`), route changes only wake it up, and the `connectivity_plus` failure that Linux throws at startup is contained. Ships `ConnectivityService` and `ConnectivityCubit`. |
| 4 | [madyan_theme_reveal](packages/madyan_theme_reveal) | **0.1.0** | New. The theme switch opens as a circle from the control the user touched: the screen is captured once and painted over, so scroll offsets, reader position and open dialogs survive the switch. |

Order matters only for step 2: publishing `madyan_quran_search` 0.1.1 requires
`madyan_arabic_normalize` 0.1.0 or 0.2.0 to exist, and both satisfy it. Steps 3
and 4 depend on nothing here.

## Work on a package

```bash
cd packages/<name>
dart pub get
dart analyze
dart test
dart pub publish --dry-run
```

## Verified before handoff

Every one of the four, from this archive: `flutter analyze` clean, `flutter pub
publish --dry-run` reports 0 warnings, and the tests pass
(madyan_arabic_normalize 11, madyan_quran_search 5, madyan_connectivity 4,
madyan_theme_reveal 1).

The app graph was solved against hosted versions only, with these four at the
versions above: it resolves, and it fails with `madyan_quran_search` pinned to
0.1.0, which is what step 2 fixes.

## License

MIT. See [LICENSE](LICENSE).
