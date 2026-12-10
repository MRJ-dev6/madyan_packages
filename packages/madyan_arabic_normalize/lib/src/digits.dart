/// Arabic-Indic digits, both directions.
///
/// The app shows numbers in Arabic-Indic (٠١٢٣٤٥٦٧٨٩) and parses what the user
/// types, which can arrive in Arabic-Indic or Persian shape. Both directions
/// live here so no screen keeps its own table.
library;

const List<String> _arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Formats an integer with Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩).
String toArabicDigits(int value) => toArabicDigitsIn(value.toString());

/// Same, for any text: every 0-9 inside [s] becomes Arabic-Indic and
/// everything else is left untouched ("14:05" -> "١٤:٠٥").
String toArabicDigitsIn(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x30 && r <= 0x39) {
      b.write(_arabicIndic[r - 0x30]);
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

/// Converts Arabic-Indic (٠-٩) and Persian (۰-۹) digits to 0-9 for parsing.
String toWesternDigits(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(r - 0x0660 + 0x30);
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      b.writeCharCode(r - 0x06F0 + 0x30);
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}
