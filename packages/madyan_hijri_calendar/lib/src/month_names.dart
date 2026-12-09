// ! The `hijri` package's own Arabic table spells four months without the
// ! hamza (ربيع الاول, جمادى الاول) and names 4 and 6 ربيع الثاني / جمادى الثاني,
// ! so that package is used for conversion only. These are the correct
// ! spellings, kept in one place.
const _hijriMonthNames = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخرة',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

/// Arabic Hijri month name (1..12). Single source for the whole app.
String hijriMonthName(int month) => _hijriMonthNames[month - 1];
