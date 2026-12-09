// Reads an ayah reference such as `2:255`, `٢:٢٥٥` or `2/255`.

// "2:255", "٢:٢٥٥" or "2/255" -> (surah, ayah). Null if it is not that shape
// or the numbers are out of range for a real surah (checked by the caller).
(int, int)? parseAyahRef(String input) {
  const ar = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final r in input.trim().runes) {
    final c = String.fromCharCode(r);
    final i = ar.indexOf(c);
    b.write(i >= 0 ? '$i' : c);
  }
  final m = RegExp(r'^(\d{1,3})\s*[:/]\s*(\d{1,3})$').firstMatch(b.toString());
  if (m == null) return null;
  return (int.parse(m.group(1)!), int.parse(m.group(2)!));
}
