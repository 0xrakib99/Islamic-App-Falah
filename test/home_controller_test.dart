import 'package:falah/controllers/app_controller.dart';
import 'package:falah/controllers/home_controller.dart';
import 'package:falah/services/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppController app;
  late DateTime fakeNow;

  setUp(() {
    Get.testMode = true;
    app = Get.put(AppController(), permanent: true);
    // Dhaka, Monday 2026-12-21 10:00 — before Dhuhr.
    fakeNow = DateTime(2026, 12, 21, 10, 0, 0);
  });

  tearDown(() async {
    await Get.deleteAll(force: true);
    Get.reset();
  });

  HomeController makeController() {
    final c = HomeController(app, clock: () => fakeNow, startTimer: false);
    c.onInit();
    return c;
  }

  test('observables are populated on init', () {
    final c = makeController();
    expect(c.todayPrayers.value, isNotNull);
    expect(c.todayPrayers.value!.times.length, Waqt.values.length);
    expect(c.nextPrayer.value, isNotNull);
    expect(c.nextPrayer.value!.waqt, Waqt.dhuhr);
    expect(c.countdown.value, c.nextPrayer.value!.time.difference(fakeNow));
    expect(c.isFriday.value, isFalse);
    expect(c.locationLabel.value, 'ঢাকা সদর, ঢাকা');
    expect(c.bangla.value, isTrue);
    c.onClose();
  });

  test('tick advances now and shrinks the countdown', () {
    final c = makeController();
    final before = c.countdown.value;
    fakeNow = fakeNow.add(const Duration(seconds: 30));
    c.tick();
    expect(c.now.value, fakeNow);
    expect(c.countdown.value, before - const Duration(seconds: 30));
    c.onClose();
  });

  test('after Isha the next prayer is tomorrow Fajr', () {
    fakeNow = DateTime(2026, 12, 21, 23, 0, 0);
    final c = makeController();
    expect(c.nextPrayer.value!.waqt, Waqt.fajr);
    expect(c.nextPrayer.value!.time.day, 22);
    c.onClose();
  });

  test('settings change refreshes home observables via worker', () async {
    final c = makeController();
    final dhakaFajr = c.todayPrayers.value!.times[Waqt.fajr];
    app.districtId.value = 8; // Chattogram district
    app.thanaId.value = 0; // district centre
    await Future<void>.delayed(Duration.zero);
    expect(c.locationLabel.value, 'চট্টগ্রাম সদর, চট্টগ্রাম');
    expect(c.todayPrayers.value!.times[Waqt.fajr], isNot(dhakaFajr));
    app.bangla.value = false;
    await Future<void>.delayed(Duration.zero);
    expect(c.bangla.value, isFalse);
    expect(c.locationLabel.value, 'Chattogram Sadar, Chattogram');
    c.onClose();
  });

  test('fenix binding recreates controller after disposal', () async {
    HomeBinding().dependencies();
    final first = Get.find<HomeController>();
    expect(first.todayPrayers.value, isNotNull);
    await Get.delete<HomeController>(force: true);
    // fenix: factory survives disposal, next find recreates instead of
    // throwing "HomeController not found".
    final second = Get.find<HomeController>();
    expect(second, isNot(same(first)));
    expect(second.todayPrayers.value, isNotNull);
    expect(second.nextPrayer.value, isNotNull);
  });
}
