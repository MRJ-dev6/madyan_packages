import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';
import 'package:madyan_quran_structure/madyan_quran_structure.dart';

/// Comparison key for a surah name or a typed query: diacritics, tatweel,
/// alef/hamza forms, ya/alef maqsura and ta marbuta are folded, the word
/// "سورة" is dropped and so is the leading "ال".
String surahKey(String input) {
  var s = input.trim().replaceFirst(RegExp(r'^\s*سورة\s+'), '');
  s = normalizeArabic(s)
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('ء', '')
      .replaceAll('گ', 'ك')
      .replaceAll('ڤ', 'ف')
      .replaceAll('چ', 'ج')
      .replaceAll('پ', 'ب');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

int editDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final c = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      var v = prev[j - 1] + c;
      if (prev[j] + 1 < v) v = prev[j] + 1;
      if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
      cur[j] = v;
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Surahs matching [query], best first. Exact and partial matches come first,
/// then names within a small edit distance (1 for short queries, 2 for long),
/// also checked against the start of the name so a half-typed name works.
/// Number and English name also match. Empty query returns all.
List<Surah> fuzzySurahs(List<Surah> all, String query) {
  final raw = query.trim();
  if (raw.isEmpty) return all;
  final k = surahKey(raw);
  final en = raw
      .toLowerCase()
      .replaceFirst(RegExp(r'^(al|an|ar|as|ash|at|az|ad|adh)[- ]'), '')
      .replaceAll('-', '');
  final scored = <(int, Surah)>[];
  for (final s in all) {
    if (s.number.toString() == raw) {
      scored.add((0, s));
      continue;
    }
    final nk = surahKey(s.nameArabic);
    final ne = s.nameEnglish
        .toLowerCase()
        .replaceFirst(RegExp(r'^(al|an|ar|as|ash|at|az|ad|adh)[- ]'), '')
        .replaceAll('-', '');
    var score = 1000;
    if (k.isNotEmpty) {
      if (nk == k) {
        score = 1;
      } else if (nk.startsWith(k)) {
        score = 2;
      } else if (nk.contains(k)) {
        score = 3;
      } else {
        final maxD = k.length <= 3 ? 0 : (k.length <= 6 ? 1 : 2);
        if (maxD > 0) {
          var d = editDistance(k, nk);
          final pre = nk.length >= k.length ? nk.substring(0, k.length) : nk;
          final dp = editDistance(k, pre);
          if (dp < d) d = dp;
          if (d <= maxD) score = 10 + d;
        }
      }
    }
    if (score == 1000 && RegExp(r"^[a-z' -]+$").hasMatch(en)) {
      if (ne.contains(en)) {
        score = 4;
      } else if (en.length >= 4 &&
          editDistance(
                en,
                ne.length >= en.length ? ne.substring(0, en.length) : ne,
              ) <=
              1) {
        score = 12;
      }
    }
    if (score < 1000) scored.add((score, s));
  }
  scored.sort(
    (a, b) => a.$1 != b.$1
        ? a.$1.compareTo(b.$1)
        : a.$2.number.compareTo(b.$2.number),
  );
  return [for (final e in scored) e.$2];
}
