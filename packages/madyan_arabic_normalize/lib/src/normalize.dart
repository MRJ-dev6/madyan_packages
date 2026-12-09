// Comparison key for Arabic search: tashkeel and Quranic marks are
// dropped and letter variants folded. The displayed text is never altered.

// Search-only normalization for Arabic. The displayed text is never altered;
// this only builds a comparison key (strip tashkeel and Quranic marks, fold
// alef/ya/ta-marbuta variants). All alefs are dropped from the KEY on both
// sides, because the Uthmani text writes many long-a sounds as a dagger alef
// (e.g. العالمين), which users type as a normal alef.
String normalizeArabic(String input) {
  final b = StringBuffer();
  for (final r in input.runes) {
    if (r == 0x0627) continue;
    if ((r >= 0x064B && r <= 0x065F) ||
        r == 0x0670 ||
        r == 0x0640 ||
        (r >= 0x06D6 && r <= 0x06ED) ||
        r == 0x08F0 ||
        (r >= 0x08F1 && r <= 0x08FF)) {
      continue;
    }
    switch (r) {
      case 0x0623: // أ
      case 0x0625: // إ
      case 0x0622: // آ
      case 0x0671: // ٱ
        continue; // alef variants are dropped from the key
      case 0x0649: // ى
        b.writeCharCode(0x064A);
      case 0x0629: // ة
        b.writeCharCode(0x0647);
      default:
        b.writeCharCode(r);
    }
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}
