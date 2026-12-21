import 'package:adhan/adhan.dart';

enum Waqt { fajr, sunrise, dhuhr, asr, maghrib, isha }

class City {
  final String nameBn;
  final String nameEn;
  final double lat;
  final double lng;
  const City(this.nameBn, this.nameEn, this.lat, this.lng);
}

const List<City> bdCities = [
  City('ঢাকা', 'Dhaka', 23.8103, 90.4125),
  City('চট্টগ্রাম', 'Chattogram', 22.3569, 91.7832),
  City('খুলনা', 'Khulna', 22.8456, 89.5403),
  City('রাজশাহী', 'Rajshahi', 24.3745, 88.6042),
  City('সিলেট', 'Sylhet', 24.9045, 91.8699),
  City('বরিশাল', 'Barishal', 22.7010, 90.3535),
  City('রংপুর', 'Rangpur', 25.7439, 89.2752),
  City('ময়মনসিংহ', 'Mymensingh', 24.7471, 90.4203),
  City('কুমিল্লা', 'Cumilla', 23.4607, 91.1809),
  City('নারায়ণগঞ্জ', 'Narayanganj', 23.6238, 90.5000),
];

class MethodOption {
  final String id;
  final String nameBn;
  final String nameEn;
  final CalculationMethod method;
  const MethodOption(this.id, this.nameBn, this.nameEn, this.method);
}

const List<MethodOption> methodOptions = [
  MethodOption(
    'karachi',
    'করাচি (বাংলাদেশ)',
    'Karachi',
    CalculationMethod.karachi,
  ),
  MethodOption(
    'mwl',
    'মুসলিম ওয়ার্ল্ড লীগ',
    'Muslim World League',
    CalculationMethod.muslim_world_league,
  ),
  MethodOption(
    'isna',
    'ISNA (উত্তর আমেরিকা)',
    'ISNA',
    CalculationMethod.north_america,
  ),
  MethodOption('egyptian', 'মিশরীয়', 'Egyptian', CalculationMethod.egyptian),
  MethodOption(
    'umm_al_qura',
    'উম্মুল কুরা (মক্কা)',
    'Umm al-Qura',
    CalculationMethod.umm_al_qura,
  ),
  MethodOption('dubai', 'দুবাই', 'Dubai', CalculationMethod.dubai),
  MethodOption('kuwait', 'কুয়েত', 'Kuwait', CalculationMethod.kuwait),
  MethodOption('qatar', 'কাতার', 'Qatar', CalculationMethod.qatar),
  MethodOption(
    'singapore',
    'সিঙ্গাপুর',
    'Singapore',
    CalculationMethod.singapore,
  ),
  MethodOption('turkey', 'তুরস্ক', 'Turkey', CalculationMethod.turkey),
];

MethodOption methodById(String id) => methodOptions.firstWhere(
  (m) => m.id == id,
  orElse: () => methodOptions.first,
);

class DayPrayers {
  final DateTime date;
  final Map<Waqt, DateTime> times;
  const DayPrayers(this.date, this.times);
}

class NextPrayer {
  final Waqt waqt;
  final DateTime time;
  const NextPrayer(this.waqt, this.time);
}

class PrayerService {
  static DayPrayers calculate({
    required DateTime date,
    required double lat,
    required double lng,
    required String methodId,
    required bool hanafi,
  }) {
    final params = methodById(methodId).method.getParameters();
    params.madhab = hanafi ? Madhab.hanafi : Madhab.shafi;
    final pt = PrayerTimes(
      Coordinates(lat, lng),
      DateComponents(date.year, date.month, date.day),
      params,
    );
    return DayPrayers(DateTime(date.year, date.month, date.day), {
      Waqt.fajr: pt.fajr.toLocal(),
      Waqt.sunrise: pt.sunrise.toLocal(),
      Waqt.dhuhr: pt.dhuhr.toLocal(),
      Waqt.asr: pt.asr.toLocal(),
      Waqt.maghrib: pt.maghrib.toLocal(),
      Waqt.isha: pt.isha.toLocal(),
    });
  }

  /// Next of the 5 prayers (sunrise is not a prayer, excluded).
  static NextPrayer nextPrayer(
    DateTime now,
    DayPrayers today,
    DayPrayers tomorrow,
  ) {
    const order = [Waqt.fajr, Waqt.dhuhr, Waqt.asr, Waqt.maghrib, Waqt.isha];
    for (final w in order) {
      final t = today.times[w]!;
      if (t.isAfter(now)) return NextPrayer(w, t);
    }
    return NextPrayer(Waqt.fajr, tomorrow.times[Waqt.fajr]!);
  }

  static String formatCountdown(Duration d, {required bool bangla}) {
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    String n(int v) => bangla ? toBanglaDigits(v.toString()) : v.toString();
    if (bangla) {
      if (h > 0) return '${n(h)} ঘণ্টা ${n(m)} মিনিট ${n(s)} সেকেন্ড';
      if (m > 0) return '${n(m)} মিনিট ${n(s)} সেকেন্ড';
      return '${n(s)} সেকেন্ড';
    }
    if (h > 0) return '${h}h ${m}m ${s}s';
    if (m > 0) return '${m}m ${s}s';
    return '${s}s';
  }

  static String toBanglaDigits(String s) {
    const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    return s.replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => bn[int.parse(m.group(0)!)],
    );
  }
}
