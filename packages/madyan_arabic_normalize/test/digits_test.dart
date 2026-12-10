import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';
import 'package:test/test.dart';

void main() {
  test('an integer becomes Arabic-Indic', () {
    expect(toArabicDigits(0), '٠');
    expect(toArabicDigits(7), '٧');
    expect(toArabicDigits(2026), '٢٠٢٦');
    expect(toArabicDigits(-5), '-٥');
  });

  test('text keeps everything that is not a digit', () {
    expect(toArabicDigitsIn('14:05'), '١٤:٠٥');
    expect(toArabicDigitsIn('صفحة 12 من 604'), 'صفحة ١٢ من ٦٠٤');
    expect(toArabicDigitsIn('لا أرقام'), 'لا أرقام');
  });

  test('Arabic-Indic and Persian digits parse back to 0-9', () {
    expect(toWesternDigits('١٤:٠٥'), '14:05');
    expect(toWesternDigits('۱۲۳'), '123');
    expect(toWesternDigits('٦٠٤'), '604');
    expect(toWesternDigits('page 12'), 'page 12');
    expect(toWesternDigits('٥ ديسمبر ٢٠٢٦م'), '5 ديسمبر 2026م');
  });

  test('the two directions round-trip', () {
    expect(toWesternDigits(toArabicDigitsIn('2026-12-09')), '2026-12-09');
  });
}
