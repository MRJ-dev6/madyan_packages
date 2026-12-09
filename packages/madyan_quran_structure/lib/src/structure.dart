import 'ayah_index.dart';

/// Juz, hizb quarter and page starts from Tanzil's metadata file
/// (quran-data.xml, (C) Tanzil.info, license cc-by). Each list holds the
/// absolute ayah number (1..6236) where the unit starts. Pages follow the
/// Madinah Mushaf's 604-page division.
class QuranStructure {
  QuranStructure(this.juzStarts, this.quarterStarts, this.pageStarts);

  final List<int> juzStarts;
  final List<int> quarterStarts;
  final List<int> pageStarts;

  static QuranStructure parse(String xml) {
    List<int> grab(String tag) {
      final re = RegExp('<$tag index="(\\d+)" sura="(\\d+)" aya="(\\d+)"');
      final m = re.allMatches(xml).toList()
        ..sort((a, b) => int.parse(a[1]!).compareTo(int.parse(b[1]!)));
      return [
        for (final x in m) absoluteAyah(int.parse(x[2]!), int.parse(x[3]!)),
      ];
    }

    return QuranStructure(grab('juz'), grab('quarter'), grab('page'));
  }

  int get pageCount => pageStarts.length;
  int get quarterCount => quarterStarts.length;

  static int _unitOf(List<int> starts, int abs) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= abs) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  int pageOf(int abs) => _unitOf(pageStarts, abs);
  int juzOf(int abs) => _unitOf(juzStarts, abs);
  int quarterOf(int abs) => _unitOf(quarterStarts, abs);

  /// 1..60 (each hizb is four quarters).
  int hizbOf(int abs) => (quarterOf(abs) - 1) ~/ 4 + 1;

  /// 0..3: which quarter of its hizb the ayah is in.
  int quarterInHizb(int abs) => (quarterOf(abs) - 1) % 4;

  /// First absolute ayah of page [p] (1-based) and the last one.
  int pageFirst(int p) => pageStarts[p - 1];
  int pageLast(int p) =>
      p >= pageStarts.length ? totalAyahs : pageStarts[p] - 1;
}
