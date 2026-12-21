import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:falah/controllers/app_controller.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:falah/services/calendar_service.dart';

void main() {
  group('Bangla calendar (Bangladesh revised)', () {
    test('21 Dec 2026 = 6 Poush 1433', () {
      expect(
        BanglaCalendar.fromGregorian(DateTime(2026, 12, 21)),
        const BanglaDate(6, 9, 1433),
      );
    });

    test('Pohela Boishakh: 14 Apr 2026 = 1 Boishakh 1433', () {
      expect(
        BanglaCalendar.fromGregorian(DateTime(2026, 4, 14)),
        const BanglaDate(1, 1, 1433),
      );
      expect(
        BanglaCalendar.fromGregorian(DateTime(2026, 4, 13)),
        const BanglaDate(30, 12, 1432),
      );
    });

    test('16 Dec 2026 = 1 Poush 1433 (Victory Day)', () {
      expect(
        BanglaCalendar.fromGregorian(DateTime(2026, 12, 16)),
        const BanglaDate(1, 9, 1433),
      );
    });

    test('21 Feb 2027 = 8 Falgun 1433', () {
      expect(
        BanglaCalendar.fromGregorian(DateTime(2027, 2, 21)),
        const BanglaDate(8, 11, 1433),
      );
    });

    test('Falgun leap year has 30 days (Feb 2028)', () {
      expect(BanglaCalendar.daysInMonth(1434, 11), 30);
      expect(BanglaCalendar.daysInMonth(1433, 11), 29);
      // 29 Feb 2028 = 16 Falgun 1434.
      expect(
        BanglaCalendar.fromGregorian(DateTime(2028, 2, 29)),
        const BanglaDate(16, 11, 1434),
      );
    });

    test('month lengths follow revised calendar', () {
      for (var m = 1; m <= 6; m++) {
        expect(BanglaCalendar.daysInMonth(1433, m), 31);
      }
      for (final m in [7, 8, 9, 10, 12]) {
        expect(BanglaCalendar.daysInMonth(1433, m), 30);
      }
    });

    test('round trip Gregorian -> Bangla -> Gregorian', () {
      for (final d in [
        DateTime(2026, 1, 1),
        DateTime(2026, 4, 14),
        DateTime(2026, 12, 21),
        DateTime(2027, 2, 21),
        DateTime(2028, 2, 29),
        DateTime(2030, 8, 15),
      ]) {
        expect(BanglaCalendar.toGregorian(BanglaCalendar.fromGregorian(d)), d);
      }
    });

    test('Poush 1433 starts 16 Dec 2026, 30 days', () {
      expect(
        BanglaCalendar.toGregorian(const BanglaDate(1, 9, 1433)),
        DateTime(2026, 12, 16),
      );
      expect(BanglaCalendar.daysInMonth(1433, 9), 30);
    });
  });

  group('Arabic/Hijri names', () {
    test('12 Arabic month names, Rajab is 7th', () {
      expect(hijriMonthsAr.length, 12);
      expect(hijriMonthsAr[6], 'رجب');
      expect(hijriMonthsBn[6], 'রজব');
      expect(hijriMonthsEn[8], 'Ramadan');
    });

    test('Arabic digits', () {
      expect(toArabicDigits(1448), '١٤٤٨');
      expect(toArabicDigits(6), '٦');
    });
  });

  testWidgets('Calendar: 3 tabs, tap day shows 3 dates, month nav', (
    tester,
  ) async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        fallbackLocale: const Locale('en'),
        home: const HijriView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('আরবি/হিজরি'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('বাংলা'), findsOneWidget);
    // Detail card shows all three calendars for today.
    expect(find.textContaining('হিজরি'), findsWidgets);
    expect(find.textContaining('বঙ্গাব্দ'), findsWidgets);
    // Switch to Bangla tab, then English tab, then next month.
    await tester.tap(find.text('বাংলা'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  });
}
