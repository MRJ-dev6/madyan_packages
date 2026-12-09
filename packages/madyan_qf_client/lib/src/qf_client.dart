import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'html_text.dart';
import 'offline_store.dart';

/// Quran Foundation content, reached only through MADYAN's own proxy
/// (a Cloudflare Worker that holds the credentials). The app never sees a QF
/// secret or QF's own address.
///
/// Rules this client enforces (QF developer terms, FAQ):
///  * QF text is NOT kept offline. Cached answers are reused for 24 hours;
///    anything older than 6 days is deleted ([purgeOld]) and never shown.
///  * The cache is never bundled and is left out of the backup file.
const kQfProxy = 'https://madyan-qf.mrj-dev666.workers.dev';

/// The public Quran Foundation API. Used only as a fallback when the worker
/// host cannot be reached at all (some ISPs block workers.dev); the worker
/// stays the primary route and is untouched.
const kQfDirect = 'https://api.quran.com/api/v4';

const kQfCachePrefix = 'qf_cache_';
const kQfFresh = Duration(hours: 24);
const kQfMaxAge = Duration(days: 6);
const kQfCredit = 'Quran data provided by Quran Foundation';

/// Editions offered in the app. Ids come from the live /resources catalogs.
class QfEdition {
  const QfEdition(
    this.id,
    this.labelAr,
    this.rtl, [
    this.nameEn = '',
    this.author,
  ]);
  final String nameEn;
  final String? author;
  final int id;
  final String labelAr;
  final bool rtl;
}

const kTafsirEditions = [
  QfEdition(926, 'الجلالين (عربي)', true, "Arabic Jalalayn Tafseer"),
  QfEdition(16, 'الميسر (عربي)', true, "Tafsir Muyassar"),
  QfEdition(91, 'السعدي (عربي)', true, "Al-Sa'di (Arabic)"),
  QfEdition(14, 'ابن كثير (عربي)', true, "Tafsir Ibn Kathir (Arabic)"),
  QfEdition(15, 'الطبري (عربي)', true, "Tafsir al-Tabari"),
  QfEdition(90, 'القرطبي (عربي)', true, "Al-Qurtubi (Arabic)"),
  QfEdition(94, 'البغوي (عربي)', true, "Tafseer Al-Baghawi"),
  QfEdition(93, 'الوسيط، طنطاوي (عربي)', true, "Al-Tafsir al-Wasit (Tantawi)"),
  QfEdition(
    925,
    'التحرير والتنوير، ابن عاشور (عربي)',
    true,
    "Arabic Tanweer Tafseer",
  ),
  QfEdition(
    169,
    'ابن كثير المختصر (English)',
    false,
    'Ibn Kathir (Abridged)',
    'Hafiz Ibn Kathir',
  ),
];
const kTranslationEdition = QfEdition(
  85,
  'Abdel Haleem (English)',
  false,
  'M.A.S. Abdel Haleem',
  'Abdul Haleem',
);

enum QfFailure { offline, unavailable }

class QfException implements Exception {
  QfException(this.kind, [this.detail = '']);
  final QfFailure kind;

  /// Every route tried and why it failed, e.g.
  /// `madyan-qf.mrj-dev666.workers.dev: مهلة 15 ث · api.quran.com: HTTP 404`.
  /// Shown to the user so a failure can be reported exactly.
  final String detail;
  @override
  String toString() => 'QfException($kind $detail)';
}

String _why(Object e) {
  if (e is TimeoutException) return 'انتهت المهلة';
  if (e is SocketException) return 'تعذّر الاتصال بالخادم';
  if (e is HandshakeException || e is TlsException) return 'فشل التشفير TLS';
  if (e is FormatException) return 'رد غير مفهوم';
  return e.runtimeType.toString();
}

class QfTafsir {
  const QfTafsir({
    required this.name,
    required this.author,
    required this.text,
    required this.verseKeys,
  });
  final String name;
  final String? author;
  final String text;

  /// Ayat this entry covers (one entry can cover a range).
  final List<String> verseKeys;
}

class QfTranslation {
  const QfTranslation({
    required this.name,
    required this.author,
    required this.text,
  });
  final String name;
  final String? author;
  final String text;
}

/// Plain text from QF's markup: paragraph breaks kept, tags and footnote
/// markers dropped. The wording itself is not touched.
String qfPlainText(String html) {
  var s = html.replaceAll(RegExp(r'<sup[^<>]{0,200}>[^<]{0,300}</sup>'), '');
  s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
  s = s.replaceAll(
    RegExp(r'</(p|div|h[1-6]|li)>', caseSensitive: false),
    '\n\n',
  );
  s = s.replaceAll(RegExp(r'<[^<>]{1,400}>'), '');
  s = s.replaceAll(RegExp(r'&lt;\s*/?\s*[a-zA-Z][^&<]{0,300}&gt;'), '');
  s = s
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");
  s = stripHtmlTags(s);
  s = s
      .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
      .replaceAll(' \n', '\n')
      .replaceAll('\n ', '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return s.trim();
}

class QfClient {
  QfClient(
    this._prefs, {
    http.Client? client,
    DateTime Function()? now,
    String baseUrl = kQfProxy,
    this.offline,
  }) : _http = client ?? http.Client(),
       _now = now ?? DateTime.now,
       _base = baseUrl;

  final SharedPreferences _prefs;
  final QfOfflineStore? offline;
  final http.Client _http;
  final DateTime Function() _now;
  final String _base;

  /// Deletes cached QF answers older than [kQfMaxAge] (or unreadable).
  Future<void> purgeOld() async {
    for (final k
        in _prefs
            .getKeys()
            .where((k) => k.startsWith(kQfCachePrefix))
            .toList()) {
      final t = _cachedAt(_prefs.getString(k));
      if (t == null || _now().difference(t) > kQfMaxAge) await _prefs.remove(k);
    }
  }

  /// Deletes every cached QF answer.
  Future<void> clearCache() async {
    for (final k
        in _prefs
            .getKeys()
            .where((k) => k.startsWith(kQfCachePrefix))
            .toList()) {
      await _prefs.remove(k);
    }
  }

  DateTime? _cachedAt(String? raw) {
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return DateTime.fromMillisecondsSinceEpoch(m['t'] as int);
    } catch (_) {
      return null;
    }
  }

  String? _cachedBody(String? raw) {
    try {
      return (jsonDecode(raw!) as Map<String, dynamic>)['b'] as String;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final key = '$kQfCachePrefix$path';
    final raw = _prefs.getString(key);
    final at = _cachedAt(raw);
    final age = at == null ? null : _now().difference(at);
    final usable = age != null && age <= kQfMaxAge && _cachedBody(raw) != null;
    if (usable && age <= kQfFresh) {
      return jsonDecode(_cachedBody(raw)!) as Map<String, dynamic>;
    }

    // Route 1: MADYAN's Worker. Route 2 (only when route 1 fails for any
    // reason, not just a dead connection): the public QF API. Every failure
    // is kept so the screen can say exactly which host failed and why.
    final tried = <String>[];
    var sawNetwork = false;
    for (final base in {_base, if (_base != kQfDirect) kQfDirect}) {
      final host = Uri.parse(base).host;
      try {
        final res = await _http
            .get(Uri.parse('$base$path'))
            .timeout(const Duration(seconds: 15));
        if (res.statusCode == 200) {
          final body = utf8.decode(res.bodyBytes);
          final parsed = jsonDecode(body) as Map<String, dynamic>;
          await _prefs.setString(
            key,
            jsonEncode({'t': _now().millisecondsSinceEpoch, 'b': body}),
          );
          return parsed;
        }
        tried.add('$host: HTTP ${res.statusCode}');
      } on FormatException {
        tried.add('$host: رد غير مفهوم');
      } catch (e) {
        sawNetwork = true;
        tried.add('$host: ${_why(e)}');
      }
    }
    final failure = sawNetwork ? QfFailure.offline : QfFailure.unavailable;
    if (usable) return jsonDecode(_cachedBody(raw)!) as Map<String, dynamic>;
    throw QfException(failure, tried.join(' · '));
  }

  /// Cached JSON read for callers outside this file (audio metadata).
  Future<Map<String, dynamic>> getJson(String path) => _get(path);

  Future<QfTafsir> tafsir(int editionId, int surah, int ayah) async {
    final local = await _offlineTafsir(
      editionId,
      surah,
      ayah,
    ).timeout(const Duration(seconds: 8), onTimeout: () => null);
    if (local != null) return local;
    final j = await _get('/tafsirs/$editionId/by_ayah/$surah:$ayah');
    final t = j['tafsir'];
    if (t is! Map) throw QfException(QfFailure.unavailable);
    final text = qfPlainText((t['text'] ?? '').toString());
    if (text.isEmpty) throw QfException(QfFailure.unavailable);
    final verses = t['verses'];
    return QfTafsir(
      name: (t['resource_name'] ?? '').toString(),
      author: null,
      text: text,
      verseKeys: verses is Map
          ? verses.keys.map((e) => e.toString()).toList()
          : [],
    );
  }

  Future<QfTafsir?> _offlineTafsir(int editionId, int surah, int ayah) async {
    final sy = offline;
    if (sy == null || !sy.isDownloaded('tafsirs', editionId)) return null;
    try {
      final row = await sy.rowFor('tafsirs', editionId, sy.verseIdOf(surah, ayah));
      if (row == null) return null;
      final text = qfPlainText(row.text);
      if (text.isEmpty) return null;
      final ed = kTafsirEditions.where((e) => e.id == editionId);
      return QfTafsir(
        name: ed.isEmpty ? '' : ed.first.nameEn,
        author: ed.isEmpty ? null : ed.first.author,
        text: text,
        verseKeys: [for (var v = row.start; v <= row.end; v++) sy.verseKeyOfId(v)],
      );
    } catch (_) {
      return null;
    }
  }

  Future<QfTranslation?> _offlineTranslation(
    int editionId,
    int surah,
    int ayah,
  ) async {
    final sy = offline;
    if (sy == null || !sy.isDownloaded('translations', editionId)) return null;
    try {
      final row = await sy.rowFor(
        'translations',
        editionId,
        sy.verseIdOf(surah, ayah),
      );
      if (row == null) return null;
      final text = qfPlainText(row.text);
      if (text.isEmpty) return null;
      return QfTranslation(
        name: kTranslationEdition.nameEn,
        author: kTranslationEdition.author,
        text: text,
      );
    } catch (_) {
      return null;
    }
  }

  Future<QfTranslation> translation(int editionId, int surah, int ayah) async {
    final local = await _offlineTranslation(
      editionId,
      surah,
      ayah,
    ).timeout(const Duration(seconds: 8), onTimeout: () => null);
    if (local != null) return local;
    final j = await _get(
      '/quran/translations/$editionId?verse_key=$surah:$ayah',
    );
    final list = j['translations'];
    if (list is! List || list.isEmpty) throw QfException(QfFailure.unavailable);
    final meta = j['meta'] is Map ? j['meta'] as Map : const {};
    final text = qfPlainText((list.first['text'] ?? '').toString());
    if (text.isEmpty) throw QfException(QfFailure.unavailable);
    return QfTranslation(
      name: (meta['translation_name'] ?? '').toString(),
      author: meta['author_name']?.toString(),
      text: text,
    );
  }
}
