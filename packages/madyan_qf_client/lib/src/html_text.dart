// ! Moved out of the app's books models: the QF plain-text cleanup needs the
// ! same stripper, and a second copy would drift.

final _tagTail = RegExp(
  r'^\s*(?:class|ms\d+)\b[^<>]{0,200}>',
); // start of a line whose tag began on the previous one

final _strayAttr = RegExp(
  r'\bclass\s*=\s*"[^"<>]{0,120}"\s*/?>?|</?\s*span\b[^<>]{0,200}/?>?',
  caseSensitive: false,
);

bool _isAsciiLetter(int c) => (c >= 65 && c <= 90) || (c >= 97 && c <= 122);

/// Removes HTML tags the source left in the text (span/matn markup), also
/// nested, self-closed (`</span/>`), cut at a line end, or split over two
/// lines. Words are never touched. One linear pass: a lone "<" (as in 5 < 6)
/// is kept, and a tag is never scanned for more than 300 characters.
String stripHtmlTags(String s) {
  if (!s.contains('<') && !s.contains('class=')) return s;
  final b = StringBuffer();
  final n = s.length;
  var i = 0;
  while (i < n) {
    final c = s.codeUnitAt(i);
    if (c != 0x3C) {
      b.writeCharCode(c);
      i++;
      continue;
    }
    var j = i + 1;
    while (j < n &&
        j < i + 6 &&
        (s.codeUnitAt(j) == 0x2F || s.codeUnitAt(j) == 0x20)) {
      j++;
    }
    if (j >= n || !_isAsciiLetter(s.codeUnitAt(j))) {
      b.writeCharCode(c);
      i++;
      continue;
    }
    var k = j;
    final limit = n < i + 300 ? n : i + 300;
    while (k < limit && s.codeUnitAt(k) != 0x3E && s.codeUnitAt(k) != 0x3C) {
      k++;
    }
    if (k < n && k < limit && s.codeUnitAt(k) == 0x3E) {
      b.write(' ');
      i = k + 1;
    } else if (k >= n) {
      b.write(' '); // tag cut at the end of the text
      i = n;
    } else {
      b.write(' '); // broken tag up to the next "<"
      i = k;
    }
  }
  return b.toString().replaceAll(_tagTail, ' ').replaceAll(_strayAttr, ' ');
}
