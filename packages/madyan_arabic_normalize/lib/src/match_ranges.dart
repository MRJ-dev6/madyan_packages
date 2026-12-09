import 'normalize.dart';

// Finds where a normalized key sits in the original text, so the
// untouched text (marks included) can be highlighted.

// Ranges (UTF-16 offsets, end exclusive) in [original] that match [key]
// (an already normalized query). Lets the search page highlight the match in
// the untouched text, tashkeel included.
List<(int, int)> matchRanges(String original, String key) {
  if (key.isEmpty) return const [];
  final norm = StringBuffer();
  final starts = <int>[]; // original offset of each normalized char
  final ends = <int>[]; // original offset after the char and its marks
  var off = 0;
  var lastKept = -1;
  for (final r in original.runes) {
    final ch = String.fromCharCode(r);
    final len = ch.length;
    final isSpace = r == 0x20;
    final n = isSpace ? ' ' : normalizeArabic(ch);
    if (n.isEmpty) {
      if (lastKept >= 0) {
        ends[lastKept] = off + len; // marks stay with the letter
      }
    } else if (isSpace && norm.isNotEmpty && norm.toString().endsWith(' ')) {
      // collapse repeated spaces
    } else {
      norm.write(n);
      for (var k = 0; k < n.length; k++) {
        starts.add(off);
        ends.add(off + len);
        lastKept = starts.length - 1;
      }
    }
    off += len;
  }
  final text = norm.toString();
  final out = <(int, int)>[];
  var i = text.indexOf(key);
  while (i >= 0) {
    out.add((starts[i], ends[i + key.length - 1]));
    i = text.indexOf(key, i + key.length);
  }
  return out;
}
