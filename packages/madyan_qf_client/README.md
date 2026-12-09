# madyan_qf_client

Tafsir and translation lookups against Quran Foundation content, with the
routing, caching and text cleanup that a reader app needs.

## How it fetches

Every request goes to the primary base URL first (an app's own proxy, which
holds the credentials), and only if that fails for any reason to the public
`api.quran.com` fallback. Every failure on the way is kept, so a screen can say
exactly which host failed and why:

```
QfException(QfFailure.offline, 'proxy.example: HTTP 502 · api.quran.com: HTTP 404')
```

`QfFailure.offline` means a network-level failure happened somewhere,
`QfFailure.unavailable` means the servers answered but not with usable content.

## The cache

Answers are cached in `SharedPreferences` under `qf_cache_`. An answer is reused
for 24 hours, and anything older than 6 days is deleted by `purgeOld()` and
never shown. `clearCache()` drops all of it. The cache is per device, never
bundled, and should be left out of any backup.

## Offline content

A host app that downloads editions can answer from its own store by passing a
`QfOfflineStore`. The client never opens a file or a database: it asks the store
for a row, and the store decides.

```dart
final qf = QfClient(prefs, offline: MyStore());
```

## Text

`qfPlainText(html)` turns QF markup into readable text: paragraph breaks kept,
tags, footnote markers and entities handled. `stripHtmlTags(text)` is the
general tag stripper it ends with, useful on its own.

## Editions

`kTafsirEditions` and `kTranslationEdition` are the editions the app offers,
with Arabic labels and the English names QF returns.

See `example/main.dart` for a runnable sample.
