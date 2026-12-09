import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';

/// Query words after the same folding used for the text. Words of one letter
/// are dropped (they match everything).
List<String> queryWords(String q, {bool strict = false}) => [
  for (final w
      in (strict ? normStrict(q) : _fold(normalizeArabic(q).toLowerCase()))
          .split(RegExp(r'\s+')))
    if (w.length > 1) w,
];

/// Strict key for modern-spelling text (tafsir, books): marks removed, hamza
/// and alef shapes folded, but alefs KEPT. So الربا (usury) never matches الرب
/// (the Lord), which the Quran key (alefs dropped) cannot tell apart.
String normStrict(String input) {
  final b = StringBuffer();
  for (final r in input.runes) {
    if ((r >= 0x064B && r <= 0x065F) ||
        r == 0x0670 ||
        r == 0x0640 ||
        (r >= 0x06D6 && r <= 0x06ED) ||
        r == 0x08F0 ||
        (r >= 0x08F1 && r <= 0x08FF)) {
      continue;
    }
    switch (r) {
      case 0x0623 || 0x0625 || 0x0622 || 0x0671:
        b.writeCharCode(0x0627);
      case 0x0649:
        b.writeCharCode(0x064A);
      case 0x0629:
        b.writeCharCode(0x0647);
      case 0x0624:
        b.writeCharCode(0x0648);
      case 0x0626:
        b.writeCharCode(0x064A);
      default:
        b.writeCharCode(r);
    }
  }
  return b.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// The Uthmani spelling writes الصلوة / الزكوة with a waw where users type
/// ا. Folding a final waw before the (folded) ta marbuta makes both spellings
/// compare equal. Applied to text and query alike.
String _fold(String n) => n.replaceAll(RegExp(r'وه(?=\s|$)'), 'ه');

/// Proclitics Arabic attaches to a word (و ف ب ل ك and ال) so that
/// "بالصلاة" still matches a search for "الصلاة" or "صلاة", but "مصلاة" does not.
final _pre = r'(?:[وفبلك]?(?:ال)?|[وف]?[بلك]?)';

/// Strict mode also closes the word: only an Arabic ending (ه ها هم ك ي نا ان ين ون ات ا ...)
/// may follow, so الربا does not match الرباعية.
const _end = r'(?:ات|ان|ين|ون|ها|هم|هما|هن|كم|نا|ه|ك|ي)?(?![\u0621-\u064A])';

final Map<String, RegExp> _reCache = {};
RegExp _wordRe(String w, [bool strict = false]) {
  if (_reCache.length > 500) _reCache.clear();
  return _reCache.putIfAbsent(
    '${strict ? 1 : 0}$w',
    () => RegExp('(?:^|\\s)$_pre${RegExp.escape(w)}${strict ? _end : ''}'),
  );
}

/// 0 = not a match. Every word must occur at the start of a word (after an
/// optional proclitic). Higher is better: the exact phrase counts most, then
/// words that appear in query order, then words that are close together.
/// [norm] must already be normalised with [normalizeArabic].
int relevance(
  String norm,
  List<String> words, {
  RegExp? phrase,
  bool strict = false,
}) {
  if (words.isEmpty) return 0;
  if (!strict) norm = _fold(norm);
  final res = [for (final w in words) _wordRe(w, strict)];
  var first = -1, last = -1, ordered = true, prev = -1;
  for (final r in res) {
    final m = r.firstMatch(norm);
    if (m == null) return 0;
    if (m.start < prev) ordered = false;
    prev = m.start;
    if (first < 0 || m.start < first) first = m.start;
    if (m.start > last) last = m.start;
  }
  var score = 10;
  final spaced = words.join(' ');
  if (words.length > 1 && (phrase ?? _wordRe(spaced, strict)).hasMatch(norm)) {
    score += 100;
  }
  if (ordered) score += 20;
  final span = last - first;
  score += (30 - span ~/ 6).clamp(0, 30);
  return score;
}

/// Where the first query word starts in the ORIGINAL [text] (for snippets).
/// Builds the folded key with a map back to original positions, because
/// folding drops alefs and marks. Falls back to 0.
int hitOffset(String text, List<String> words, {bool strict = false}) {
  final b = StringBuffer(' ');
  final map = <int>[0];
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (c.trim().isEmpty) {
      if (b.length > 0 && !b.toString().endsWith(' ')) {
        b.write(' ');
        map.add(i);
      }
      continue;
    }
    for (final u
        in (strict ? normStrict(c) : normalizeArabic(c).toLowerCase())
            .codeUnits) {
      b.writeCharCode(u);
      map.add(i);
    }
  }
  final key = b.toString();
  for (final w in words) {
    // Probe without the last two letters: the fold may rewrite word endings.
    final probe = w.length > 4 ? w.substring(0, w.length - 2) : w;
    final m = _wordRe(probe).firstMatch(key); // probe is a prefix on purpose
    if (m != null) {
      var at = m.start;
      while (at < key.length - 1 && key[at] == ' ') {
        at++;
      }
      return at < map.length ? map[at] : 0;
    }
  }
  return 0;
}
