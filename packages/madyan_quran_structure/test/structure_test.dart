import 'package:madyan_quran_structure/madyan_quran_structure.dart';
import 'package:test/test.dart';

/// The shape Tanzil's quran-data.xml uses for the three tables, with a short
/// fixture so the parse and the lookups are checked without the app's asset.
const _xml = '''
<quran>
  <juzs>
    <juz index="1" sura="1" aya="1"/>
    <juz index="2" sura="2" aya="142"/>
    <juz index="3" sura="3" aya="93"/>
  </juzs>
  <quarters>
    <quarter index="1" sura="1" aya="1"/>
    <quarter index="2" sura="2" aya="26"/>
    <quarter index="3" sura="2" aya="142"/>
  </quarters>
  <pages>
    <page index="1" sura="1" aya="1"/>
    <page index="2" sura="2" aya="1"/>
    <page index="3" sura="2" aya="142"/>
  </pages>
</quran>
''';

void main() {
  final q = QuranStructure.parse(_xml);

  test('parse reads the three tables in index order', () {
    expect(q.juzStarts.length, 3);
    expect(q.quarterStarts.length, 3);
    expect(q.pageStarts.length, 3);
    expect(q.pageStarts, orderedEquals([...q.pageStarts]..sort()));
    expect(q.pageCount, 3);
    expect(q.quarterCount, 3);
  });

  test('juz, quarter and page lookups', () {
    expect(q.juzOf(absoluteAyah(1, 1)), 1);
    expect(q.juzOf(absoluteAyah(2, 141)), 1);
    expect(q.juzOf(absoluteAyah(2, 142)), 2);
    expect(q.pageOf(absoluteAyah(2, 1)), 2);
    expect(q.quarterOf(absoluteAyah(2, 26)), 2);
  });

  test('hizb is four quarters, and quarters run 0..3 inside it', () {
    expect(q.hizbOf(absoluteAyah(1, 1)), 1);
    expect(q.quarterInHizb(absoluteAyah(1, 1)), 0);
    expect(q.hizbOf(absoluteAyah(2, 142)), 1);
  });

  test('a page runs from its own start to the ayah before the next page', () {
    expect(q.pageFirst(1), absoluteAyah(1, 1));
    expect(q.pageLast(2), absoluteAyah(2, 141));
  });
}
