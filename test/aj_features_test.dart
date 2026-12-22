import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:falah/controllers/aj_controller.dart';
import 'package:falah/data/aj_data.dart';

void main() {
  test('Friday countdown: next Friday, today rolls to next week', () {
    // 2026-12-21 is Monday; next Friday 2026-12-25.
    final mon = DateTime(2026, 12, 21, 12);
    expect(AjController.nextFriday(mon), DateTime(2026, 12, 25));
    expect(AjController.fridayCountdown(mon).inDays, 3);
    final fri = DateTime(2026, 12, 25, 12);
    expect(AjController.fridayCountdown(fri).inDays, 6);
  });

  test('greeting by time', () {
    expect(AjController.greetingKey(DateTime(2026, 1, 1, 8)), 'greet_morning');
    expect(AjController.greetingKey(DateTime(2026, 1, 1, 20)), 'greet_night');
  });

  test('custom reminder planner respects days and future only', () {
    final now = DateTime(2026, 12, 21, 12); // Monday
    final plan = AjController.planCustomReminders([
      {
        'id': 1,
        'title': 'Kahf',
        'minutes': 7 * 60,
        'days': [5],
        'enabled': true,
      },
      {
        'id': 2,
        'title': 'Off',
        'minutes': 7 * 60,
        'days': [],
        'enabled': false,
      },
      {
        'id': 3,
        'title': 'Daily',
        'minutes': 13 * 60,
        'days': [],
        'enabled': true,
      },
    ], now);
    expect(plan.where((r) => r.title == 'Off'), isEmpty);
    expect(plan.first.title, 'Daily');
    expect(plan.first.time, DateTime(2026, 12, 21, 13));
    final kahf = plan.where((r) => r.title == 'Kahf').toList();
    expect(kahf.first.time.weekday, DateTime.friday);
    expect(kahf.length, 2); // two Fridays in 14 days
  });

  test('tracker stats from stored data', () {
    final aj = AjController();
    aj.duroodDaily['2026-12-21'] = 33;
    aj.quranAyahsDaily['2026-12-21'] = 10;
    aj.goodDeedChecks['2026-12-21_sadaqah'] = true;
    final s = aj.statsForRange(
      DateTime(2026, 12, 21),
      DateTime(2026, 12, 21),
      (_) => 5,
    );
    expect(s.prayer, 5);
    expect(s.durood, 33);
    expect(s.quran, 10);
    expect(s.deeds, 1);
  });

  test('quiz and articles data sane', () {
    expect(quizQuestions.length, 10);
    for (final q in quizQuestions) {
      expect(q.answer, inInclusiveRange(0, q.optionsBn.length - 1));
      expect(q.optionsBn.length, q.optionsEn.length);
    }
    expect(articles.length, greaterThanOrEqualTo(8));
    expect(fridaySunnah.length, 10);
  });

  test('no onboarding: splash then Home shell directly', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('SplashView')); // logo splash stays
    expect(main, contains('SplashGate'));
    expect(main, contains('return const Shell();'));
    for (final p in [
      'lib/main.dart',
      'lib/controllers/aj_controller.dart',
      'lib/screens/aj_views.dart',
      'lib/screens/main_views.dart',
      'lib/core/translations.dart',
    ]) {
      expect(
        File(p).readAsStringSync().toLowerCase(),
        isNot(contains('onboard')),
        reason: p,
      );
    }
  });
}
