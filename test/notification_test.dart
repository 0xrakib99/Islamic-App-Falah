import 'package:falah/controllers/app_controller.dart';
import 'package:falah/services/notification_service.dart';
import 'package:falah/services/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DayPrayers fakeDay(DateTime date) {
  DateTime at(int h, int m) => DateTime(date.year, date.month, date.day, h, m);
  return DayPrayers(date, {
    Waqt.fajr: at(5, 15),
    Waqt.sunrise: at(6, 36),
    Waqt.dhuhr: at(11, 57),
    Waqt.asr: at(15, 40),
    Waqt.maghrib: at(17, 16),
    Waqt.isha: at(18, 37),
  });
}

void main() {
  final days = [
    fakeDay(DateTime(2026, 12, 21)),
    fakeDay(DateTime(2026, 12, 22)),
  ];
  const allOn = {
    Waqt.fajr: true,
    Waqt.sunrise: false,
    Waqt.dhuhr: true,
    Waqt.asr: true,
    Waqt.maghrib: true,
    Waqt.isha: true,
  };

  test('plan: future only, sunrise excluded, advance offset applied', () {
    // Noon on day 1: Fajr/Dhuhr passed, Asr/Maghrib/Isha remain today,
    // plus all 5 tomorrow. Advance 10 min doubles each (all advances are
    // still in the future at noon except none today before Asr).
    final plan = ReminderPlanner.plan(
      now: DateTime(2026, 12, 21, 12, 0),
      days: days,
      masterEnabled: true,
      enabled: allOn,
      advanceMinutes: 10,
    );
    expect(plan.where((r) => r.waqt == Waqt.sunrise), isEmpty);
    expect(
      plan.every((r) => r.time.isAfter(DateTime(2026, 12, 21, 12))),
      isTrue,
    );
    // (3 today + 5 tomorrow) waqt + same number of advances.
    expect(plan.length, 16);
    final asrAdvance = plan.firstWhere(
      (r) => r.waqt == Waqt.asr && r.isAdvance,
    );
    expect(asrAdvance.time, DateTime(2026, 12, 21, 15, 30));
    final asr = plan.firstWhere((r) => r.waqt == Waqt.asr && !r.isAdvance);
    expect(asr.time, DateTime(2026, 12, 21, 15, 40));
    // Sorted by time, unique ids.
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].time.isBefore(plan[i - 1].time), isFalse);
    }
    expect(plan.map((r) => r.id).toSet().length, plan.length);
  });

  test('plan: master off and disabled waqt produce nothing', () {
    expect(
      ReminderPlanner.plan(
        now: DateTime(2026, 12, 21),
        days: days,
        masterEnabled: false,
        enabled: allOn,
        advanceMinutes: 10,
      ),
      isEmpty,
    );
    final onlyFajr = {for (final w in Waqt.values) w: w == Waqt.fajr};
    final plan = ReminderPlanner.plan(
      now: DateTime(2026, 12, 21),
      days: days,
      masterEnabled: true,
      enabled: onlyFajr,
      advanceMinutes: 0,
    );
    expect(plan.length, 2);
    expect(plan.every((r) => r.waqt == Waqt.fajr && !r.isAdvance), isTrue);
  });

  test('plan: advance in the past is dropped, waqt kept', () {
    // 5 minutes before Asr with 10-minute advance: advance already passed.
    final plan = ReminderPlanner.plan(
      now: DateTime(2026, 12, 21, 15, 35),
      days: [days.first],
      masterEnabled: true,
      enabled: allOn,
      advanceMinutes: 10,
    );
    expect(plan.where((r) => r.waqt == Waqt.asr && r.isAdvance), isEmpty);
    expect(plan.where((r) => r.waqt == Waqt.asr && !r.isAdvance).length, 1);
  });

  test('notification settings persistence', () async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController();
    await c.load();
    expect(c.notifEnabled.value, isTrue);
    expect(c.advanceMinutes.value, 10);
    expect(c.waqtNotif[Waqt.sunrise], isFalse);
    expect(c.waqtNotif[Waqt.fajr], isTrue);

    await c.setAdvanceMinutes(15);
    await c.setNotifSound(false);
    await c.setWaqtNotif(Waqt.sunrise, true);
    await c.setWaqtNotif(Waqt.isha, false);

    final c2 = AppController();
    await c2.load();
    expect(c2.advanceMinutes.value, 15);
    expect(c2.notifSound.value, isFalse);
    expect(c2.waqtNotif[Waqt.sunrise], isTrue);
    expect(c2.waqtNotif[Waqt.isha], isFalse);
  });
}
