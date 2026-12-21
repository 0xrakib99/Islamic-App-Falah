import 'package:falah/controllers/app_controller.dart';
import 'package:falah/services/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Dhaka, 21 Dec 2026, fixed Karachi method + Hanafi Asr (v19).
  final day = PrayerService.calculate(
    date: DateTime(2026, 12, 21),
    lat: 23.8103,
    lng: 90.4125,
  );
  final tomorrow = PrayerService.calculate(
    date: DateTime(2026, 12, 22),
    lat: 23.8103,
    lng: 90.4125,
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

  test('Asr is fixed Hanafi (Dhaka 21 Dec about 15:40 local)', () {
    // Shafi Asr would fall roughly an hour earlier; the fixed Hanafi
    // Asr in Dhaka on 21 Dec is about 15:40 (UTC+6).
    final asrBd = day.times[Waqt.asr]!.toUtc().add(const Duration(hours: 6));
    expect(asrBd.hour, 15);
    expect(asrBd.minute, inInclusiveRange(35, 45));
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
    // v19: a previously saved Shafi choice is cleared on load
    // (Asr is fixed Hanafi, no madhab setting).
    SharedPreferences.setMockInitialValues({'hanafi': false});
    final c = AppController();
    await c.load();
    expect(c.bangla.value, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('hanafi'), isNull);
    await c.setLocation(36, 281); // Sylhet district, Sylhet Sadar thana
    await c.setBangla(false);

    final c2 = AppController();
    await c2.load();
    expect(c2.districtId.value, 36);
    expect(c2.thanaId.value, 281);
    expect(
      c2.locationLabel,
      contains('Sylhet'),
    ); // language set to English above
    expect(c2.bangla.value, isFalse);
  });
}
