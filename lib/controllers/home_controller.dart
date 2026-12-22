import 'dart:async';

import 'package:get/get.dart';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/services/prayer_service.dart';

/// Registers [HomeController] lazily with `fenix: true`, so if GetX ever
/// disposes it (leaving the home tab / route), the next `Get.find` recreates
/// it instead of throwing "HomeController not found".
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(Get.find<AppController>()),
      fenix: true,
    );
  }
}

/// Reactive state for the home screen.
///
/// All home data lives in Rx observables and the view wraps each section in
/// `Obx`, so only the section whose data changed rebuilds — no `setState`
/// for home data. The 1-second countdown timer lives here and is cancelled
/// in [onClose] together with the settings workers.
class HomeController extends GetxController {
  HomeController(this.app, {DateTime Function()? clock, this.startTimer = true})
    : _clock = clock ?? DateTime.now;

  final AppController app;
  final DateTime Function() _clock;
  final bool startTimer;

  /// Current time, updated every second by the timer.
  final now = DateTime.now().obs;

  /// Today's prayer times for the selected location.
  final todayPrayers = Rxn<DayPrayers>();

  /// The next of the five prayers (tomorrow's Fajr after Isha).
  final nextPrayer = Rxn<NextPrayer>();

  /// Time remaining until [nextPrayer], updated every second.
  final countdown = Duration.zero.obs;

  /// Whether today is Friday (shows the Jummah greeting).
  final isFriday = false.obs;

  /// Selected district/thana / GPS label, mirrors the app settings.
  final locationLabel = ''.obs;

  /// Mirrors the language setting so Obx sections rebuild on change.
  final bangla = true.obs;

  /// Yesterday/tomorrow times, for Isha range + pre-Fajr arc progress.
  final yesterdayPrayers = Rxn<DayPrayers>();
  final tomorrowPrayers = Rxn<DayPrayers>();
  Timer? _timer;
  final List<Worker> _workers = [];

  @override
  void onInit() {
    super.onInit();
    refreshPrayers();
    // Any setting that affects prayer times or labels refreshes home state.
    _workers.add(
      everAll([
        app.bangla,
        app.districtId,
        app.thanaId,
        app.useGps,
        app.gpsLat,
        app.gpsLng,
      ], (_) => refreshPrayers()),
    );
    if (startTimer) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (final w in _workers) {
      w.dispose();
    }
    _workers.clear();
    super.onClose();
  }

  /// Recomputes today/tomorrow prayer times from the current settings.
  void refreshPrayers() {
    now.value = _clock();
    bangla.value = app.bangla.value;
    locationLabel.value = app.locationLabel;
    todayPrayers.value = PrayerService.calculate(
      date: now.value,
      lat: app.lat,
      lng: app.lng,
    );
    yesterdayPrayers.value = PrayerService.calculate(
      date: now.value.subtract(const Duration(days: 1)),
      lat: app.lat,
      lng: app.lng,
    );
    tomorrowPrayers.value = PrayerService.calculate(
      date: now.value.add(const Duration(days: 1)),
      lat: app.lat,
      lng: app.lng,
    );
    _updateNext();
  }

  /// One timer step: advance [now], roll the day over at midnight, and
  /// refresh the next prayer + countdown.
  void tick() {
    final t = _clock();
    final previousDay = now.value.day;
    now.value = t;
    if (t.day != previousDay || todayPrayers.value == null) {
      refreshPrayers();
      return;
    }
    _updateNext();
  }

  void _updateNext() {
    final today = todayPrayers.value;
    final tomorrow = tomorrowPrayers.value;
    if (today == null || tomorrow == null) return;
    final next = PrayerService.nextPrayer(now.value, today, tomorrow);
    nextPrayer.value = next;
    final remaining = next.time.difference(now.value);
    countdown.value = remaining.isNegative ? Duration.zero : remaining;
    isFriday.value = now.value.weekday == DateTime.friday;
  }
}
