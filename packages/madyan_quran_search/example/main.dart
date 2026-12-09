import 'package:madyan_arabic_normalize/madyan_arabic_normalize.dart';
import 'package:madyan_quran_search/madyan_quran_search.dart';

void main() {
  const text = 'الصلاة عماد الدين';
  final q = queryWords('الصلاة الدين');
  print('relevance: ${relevance(' ${normalizeArabic(text)}', q)}');
  print('offset: ${hitOffset(text, q)}');
  print('no match: ${relevance(' ${normalizeArabic('مصلاة')}', q)}');
}
