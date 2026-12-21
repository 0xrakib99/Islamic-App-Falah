import 'package:falah/controllers/app_controller.dart';
import 'package:falah/services/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Dhaka, 21 Dec 2026, Karachi method, Hanafi.
  final day = PrayerService.calculate(
    date: DateTime(2026, 12, 21),
    lat: 23.8103,
    lng: 90.4125,
    methodId: 'karachi',
    hanafi: true,
  );
  final tomorrow = PrayerService.calculate(
    date: DateTime(2026, 12, 22),
    lat: 23.8103,
    lng: 90.4125,
    methodId: 'karachi',
    hanafi: true,
  );

  test('Dhaka prayer times are in order and sane', () {
    final t = day.times;
    expect(t[Waqt.fajr]!.isBefore(t[Waqt.sunrise]!), isTrue);
    expect(t[Waqt.sunrise]!.isBefore(t[Waqt.dhuhr]!), isTrue);
    expect(t[Waqt.dhuhr]!.isBefore(t[Waqt.asr]!), isTrue);
    expect(t[Waqt.asr]!.isBefore(t[Waqt.maghrib]!), isTrue);
    expect(t[Waqt.maghrib]!.isBefore(t[Waqt.isha]!), isTrue);
    // December in Dhaka: Fajr roughly 5:00-5:40, Maghrib roughly 17:10-17:40 local.
    // (Test host timezone may differ; check UTC+6 conversion explicitly.)
    final fajrBd = t[Waqt.fajr]!.toUtc().add(const Duration(hours: 6));
    final maghribBd = t[Waqt.maghrib]!.toUtc().add(const Duration(hours: 6));
    expect(fajrBd.hour, inInclusiveRange(4, 6));
    expect(maghribBd.hour, 17);
  });

  test('Hanafi Asr is later than Shafi Asr', () {
    final shafi = PrayerService.calculate(
      date: DateTime(2026, 12, 21),
      lat: 23.8103,
      lng: 90.4125,
      methodId: 'karachi',
      hanafi: false,
    );
    expect(day.times[Waqt.asr]!.isAfter(shafi.times[Waqt.asr]!), isTrue);
  });

  test('next prayer: before Fajr, between, after Isha', () {
    final fajr = day.times[Waqt.fajr]!;
    var n = PrayerService.nextPrayer(
      fajr.subtract(const Duration(minutes: 30)),
      day,
      tomorrow,
    );
    expect(n.waqt, Waqt.fajr);

    n = PrayerService.nextPrayer(
      day.times[Waqt.dhuhr]!.add(const Duration(minutes: 1)),
      day,
      tomorrow,
    );
    expect(n.waqt, Waqt.asr);

    n = PrayerService.nextPrayer(
      day.times[Waqt.isha]!.add(const Duration(minutes: 1)),
      day,
      tomorrow,
    );
    expect(n.waqt, Waqt.fajr);
    expect(n.time, tomorrow.times[Waqt.fajr]);
  });

  test('countdown formatting', () {
    expect(
      PrayerService.formatCountdown(
        const Duration(hours: 2, minutes: 3, seconds: 4),
        bangla: false,
      ),
      '2h 3m 4s',
    );
    expect(
      PrayerService.formatCountdown(
        const Duration(minutes: 5, seconds: 6),
        bangla: true,
      ),
      '৫ মিনিট ৬ সেকেন্ড',
    );
  });

  test('settings persistence', () async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController();
    await c.load();
    expect(c.bangla.value, isTrue);
    expect(c.methodId.value, 'karachi');
    await c.setMethod('mwl');
    await c.setHanafi(false);
    await c.setLocation(36, 281); // Sylhet district, Sylhet Sadar thana
    await c.setBangla(false);

    final c2 = AppController();
    await c2.load();
    expect(c2.methodId.value, 'mwl');
    expect(c2.hanafi.value, isFalse);
    expect(c2.districtId.value, 36);
    expect(c2.thanaId.value, 281);
    expect(
      c2.locationLabel,
      contains('Sylhet'),
    ); // language set to English above
    expect(c2.bangla.value, isFalse);
  });
}
