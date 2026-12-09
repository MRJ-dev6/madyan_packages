import 'package:test/test.dart';
import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';
import 'package:madyan_quran_search/madyan_quran_search.dart';

int sc(String text, String q) =>
    relevance(' ${normalizeArabic(text)}', queryWords(q));

void main() {
  test('all words required, no match inside another word', () {
    expect(sc('الصلاة عماد الدين', 'الصلاة الدين'), greaterThan(0));
    expect(sc('الصلاة عماد الدين', 'الصلاة الزكاة'), 0);
    expect(sc('مصلاة', 'صلاة'), 0);
    expect(sc('وبالصلاة', 'الصلاة'), greaterThan(0));
  });

  test('phrase ranks above scattered words', () {
    expect(
      sc('باب صلاة الجمعة', 'صلاة الجمعة'),
      greaterThan(sc('الجمعة وفيها ذكر صلاة', 'صلاة الجمعة')),
    );
  });

  strictTests();

  uthmaniTests();
}

void uthmaniTests() {
  test('uthmani waw spelling matches typed alef', () {
    expect(
      sc(
        'وَأَوْصَانِى بِٱلصَّلَوٰةِ وَٱلزَّكَوٰةِ مَا دُمْتُ حَيًّا',
        'الصلاة والزكاة',
      ),
      greaterThan(100),
    );
  });
}

void strictTests() {
  int st(String text, String q) => relevance(
    ' ${normStrict(text)}',
    queryWords(q, strict: true),
    strict: true,
  );
  test('strict: usury is not the Lord, and not a longer word', () {
    expect(st('أكل الربا حرام', 'الربا'), greaterThan(0));
    expect(st('يا رب العالمين الرب سبحانه', 'الربا'), 0);
    expect(st('في الرباعية ركعتين', 'الربا'), 0);
    expect(st('والرب سبحانه', 'الرب'), greaterThan(0));
    expect(st('الربا', 'الرب'), 0);
  });
}
