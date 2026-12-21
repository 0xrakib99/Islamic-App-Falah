/// Calendar conversions for Falah: Bangla (Bangladesh revised civil
/// calendar, Bangla Academy 2019), plus name tables for the Hijri/Arabic
/// and English calendars. Hijri conversion itself uses the `hijri`
/// package, the same source as the home screen, so dates always match.
///
/// Bangladesh revised Bangla calendar rules:
/// - The year starts on 14 April (Pohela Boishakh).
/// - Month lengths: first six months 31 days, next five 30 days,
///   Falgun 29 days (30 in a Gregorian leap year).
/// Example: 21 December 2026 = 6 Poush 1433.
library;

class BanglaDate {
  final int day;
  final int month; // 1..12, Boishakh = 1
  final int year;
  const BanglaDate(this.day, this.month, this.year);

  @override
  bool operator ==(Object other) =>
      other is BanglaDate &&
      day == other.day &&
      month == other.month &&
      year == other.year;

  @override
  int get hashCode => Object.hash(day, month, year);

  @override
  String toString() => '$day/$month/$year BS';
}

class BanglaCalendar {
  static const monthsBn = [
    'বৈশাখ',
    'জ্যৈষ্ঠ',
    'আষাঢ়',
    'শ্রাবণ',
    'ভাদ্র',
    'আশ্বিন',
    'কার্তিক',
    'অগ্রহায়ণ',
    'পৌষ',
    'মাঘ',
    'ফাল্গুন',
    'চৈত্র',
  ];

  static const monthsEn = [
    'Boishakh',
    'Jaistha',
    'Ashar',
    'Shrabon',
    'Bhadro',
    'Ashin',
    'Kartik',
    'Agrahayan',
    'Poush',
    'Magh',
    'Falgun',
    'Chaitra',
  ];

  /// Weekday names, Monday first (DateTime.weekday 1..7).
  static const weekdaysBn = [
    'সোমবার',
    'মঙ্গলবার',
    'বুধবার',
    'বৃহস্পতিবার',
    'শুক্রবার',
    'শনিবার',
    'রবিবার',
  ];

  static const weekdaysEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static bool _isLeap(int gregorianYear) =>
      (gregorianYear % 4 == 0 && gregorianYear % 100 != 0) ||
      gregorianYear % 400 == 0;

  /// Days in a Bangla month. Falgun (11) falls in February of
  /// Gregorian year (banglaYear + 594), so it gains a day in leap years.
  static int daysInMonth(int banglaYear, int month) {
    if (month >= 1 && month <= 6) return 31;
    if (month == 11) return _isLeap(banglaYear + 594) ? 30 : 29;
    return 30;
  }

  /// Gregorian date of 1 Boishakh of [banglaYear] (14 April).
  static DateTime yearStart(int banglaYear) =>
      DateTime(banglaYear + 593, 4, 14);

  static BanglaDate fromGregorian(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    var year = d.year - 593;
    var start = yearStart(year);
    if (d.isBefore(start)) {
      year -= 1;
      start = yearStart(year);
    }
    var remaining = d.difference(start).inDays;
    var month = 1;
    while (remaining >= daysInMonth(year, month)) {
      remaining -= daysInMonth(year, month);
      month++;
    }
    return BanglaDate(remaining + 1, month, year);
  }

  static DateTime toGregorian(BanglaDate b) {
    var offset = b.day - 1;
    for (var m = 1; m < b.month; m++) {
      offset += daysInMonth(b.year, m);
    }
    final start = yearStart(b.year);
    return DateTime(start.year, start.month, start.day + offset);
  }
}

/// Arabic names of the Hijri months, Muharram first.
const hijriMonthsAr = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الثاني',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

/// Bangla names of the Hijri months, Muharram first.
const hijriMonthsBn = [
  'মুহররম',
  'সফর',
  'রবিউল আউয়াল',
  'রবিউস সানি',
  'জমাদিউল আউয়াল',
  'জমাদিউস সানি',
  'রজব',
  'শাবান',
  'রমজান',
  'শাওয়াল',
  'জিলকদ',
  'জিলহজ',
];

/// English (transliterated) names of the Hijri months, Muharram first.
const hijriMonthsEn = [
  'Muharram',
  'Safar',
  'Rabi al-Awwal',
  'Rabi al-Thani',
  'Jumada al-Ula',
  'Jumada al-Akhirah',
  'Rajab',
  'Shaban',
  'Ramadan',
  'Shawwal',
  'Dhul-Qadah',
  'Dhul-Hijjah',
];

/// Convert Latin digits to Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩).
String toArabicDigits(Object value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => digits[int.parse(m.group(0)!)],
  );
}
