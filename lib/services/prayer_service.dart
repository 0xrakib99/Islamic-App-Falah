import 'package:adhan/adhan.dart';

enum Waqt { fajr, sunrise, dhuhr, asr, maghrib, isha }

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
  }) {
    // Fixed Karachi calculation + Hanafi Asr (Bangladesh standard);
    // no user setting for either (v17/v19).
    final params = CalculationMethod.karachi.getParameters();
    params.madhab = Madhab.hanafi;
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

  /// The five daily prayers in order (sunrise excluded).
  static const fiveWaqt = [
    Waqt.fajr,
    Waqt.dhuhr,
    Waqt.asr,
    Waqt.maghrib,
    Waqt.isha,
  ];

  /// Start–end range of [w] on [today]: the end is when the next
  /// period begins (Fajr ends at sunrise, Isha ends at tomorrow's Fajr).
  static (DateTime, DateTime) waqtRange(
    Waqt w,
    DayPrayers today,
    DayPrayers tomorrow,
  ) {
    final start = today.times[w]!;
    final end = switch (w) {
      Waqt.fajr => today.times[Waqt.sunrise]!,
      Waqt.sunrise => today.times[Waqt.dhuhr]!,
      Waqt.dhuhr => today.times[Waqt.asr]!,
      Waqt.asr => today.times[Waqt.maghrib]!,
      Waqt.maghrib => today.times[Waqt.isha]!,
      Waqt.isha => tomorrow.times[Waqt.fajr]!,
    };
    return (start, end);
  }

  /// The waqt period [now] falls in and when it started. Before Fajr
  /// that is yesterday's Isha; between sunrise and Dhuhr it is Fajr's
  /// period having ended, reported as sunrise so callers can show the
  /// next prayer (Dhuhr) counting down from sunrise.
  static (Waqt, DateTime) currentPeriod(
    DateTime now,
    DayPrayers yesterday,
    DayPrayers today,
  ) {
    if (now.isBefore(today.times[Waqt.fajr]!)) {
      return (Waqt.isha, yesterday.times[Waqt.isha]!);
    }
    var current = Waqt.fajr;
    for (final w in Waqt.values) {
      if (!today.times[w]!.isAfter(now)) current = w;
    }
    return (current, today.times[current]!);
  }

  /// Chasht (Duha) window: shortly after sunrise until just before
  /// Dhuhr (zawal). Returns (start, end).
  static (DateTime, DateTime) chashtWindow(DayPrayers today) => (
    today.times[Waqt.sunrise]!.add(const Duration(minutes: 15)),
    today.times[Waqt.dhuhr]!.subtract(const Duration(minutes: 6)),
  );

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
