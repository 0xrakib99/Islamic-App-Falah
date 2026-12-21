import 'package:falah/controllers/app_controller.dart';
import 'package:falah/data/bd_locations.dart';
import 'package:falah/services/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Bangladesh data: 64 districts, 495 thana/upazila, all with coords', () {
    expect(bdDistricts.length, 64);
    var thanaCount = 0;
    for (final d in bdDistricts) {
      expect(d.nameBn, isNotEmpty);
      expect(d.nameEn, isNotEmpty);
      expect(isInBangladesh(d.lat, d.lng), isTrue, reason: d.nameEn);
      expect(d.thanas, isNotEmpty, reason: d.nameEn);
      thanaCount += d.thanas.length;
      for (final t in d.thanas) {
        expect(t.nameBn, isNotEmpty);
        expect(t.nameEn, isNotEmpty);
        expect(isInBangladesh(t.lat, t.lng), isTrue, reason: t.nameEn);
      }
    }
    expect(thanaCount, 495);
    // District ids and thana ids are unique.
    expect(bdDistricts.map((d) => d.id).toSet().length, 64);
    expect(
      bdDistricts.expand((d) => d.thanas).map((t) => t.id).toSet().length,
      495,
    );
  });

  test('GPS bounds: Bangladesh only', () {
    expect(isInBangladesh(23.81, 90.41), isTrue); // Dhaka
    expect(isInBangladesh(21.43, 91.97), isTrue); // Cox's Bazar
    expect(isInBangladesh(22.57, 88.36), isFalse); // Kolkata
    expect(isInBangladesh(25.20, 55.27), isFalse); // Dubai
    expect(isInBangladesh(51.50, -0.12), isFalse); // London
  });

  test('nearest thana labels GPS inside Bangladesh', () {
    final (d, t) = nearestBdThana(23.85, 90.25); // near Savar, Dhaka
    expect(d.nameEn, 'Dhaka');
    expect(t.nameEn, 'Savar');
  });

  test('district/thana selection persists and drives coordinates', () async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController();
    await c.load();
    expect(c.district.nameEn, 'Dhaka');
    expect(c.thana, isNull); // district centre
    await c.setLocation(8, 66); // Chattogram district, Sitakunda thana
    expect(c.locationLabel, 'সীতাকুন্ড, চট্টগ্রাম');
    expect(c.lat, closeTo(22.54, 0.1));
    expect(c.useGps.value, isFalse);

    final c2 = AppController();
    await c2.load();
    expect(c2.districtId.value, 8);
    expect(c2.thanaId.value, 66);
    expect(c2.locationLabel, 'সীতাকুন্ড, চট্টগ্রাম');
  });

  test('legacy city selection migrates to its district centre', () async {
    SharedPreferences.setMockInitialValues({'cityIndex': 1}); // Chattogram
    final c = AppController();
    await c.load();
    expect(c.district.nameEn, 'Chattogram');
    expect(c.thanaId.value, 0);
  });

  test('saved GPS outside Bangladesh is ignored on load', () async {
    SharedPreferences.setMockInitialValues({
      'useGps': true,
      'gpsLat': 25.20,
      'gpsLng': 55.27, // Dubai
    });
    final c = AppController();
    await c.load();
    expect(c.useGps.value, isFalse);
    expect(c.district.nameEn, 'Dhaka');
  });

  test('prayer times differ between Dhaka and Chattogram', () {
    final dhaka = bdDistrictById(47);
    final chattogram = bdDistrictById(8);
    DayPrayers calc(BdDistrict d) => PrayerService.calculate(
      date: DateTime(2026, 12, 21),
      lat: d.lat,
      lng: d.lng,
      methodId: 'karachi',
      hanafi: true,
    );
    final a = calc(dhaka);
    final b = calc(chattogram);
    // Chattogram is east of Dhaka: Fajr and Maghrib are earlier there.
    expect(b.times[Waqt.fajr]!.isBefore(a.times[Waqt.fajr]!), isTrue);
    expect(b.times[Waqt.maghrib]!.isBefore(a.times[Waqt.maghrib]!), isTrue);
    expect(
      a.times[Waqt.fajr]!.difference(b.times[Waqt.fajr]!).inMinutes,
      greaterThan(3),
    );
  });
}
