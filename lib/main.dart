import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/controllers/aj_controller.dart';
import 'package:falah/controllers/home_controller.dart';
import 'package:falah/services/notification_service.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/feature_views.dart' show QuranData;
import 'package:falah/screens/aj_views.dart' show OnboardingView;
import 'package:falah/screens/main_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('bn');
  await initializeDateFormatting('en');
  final controller = Get.put(AppController(), permanent: true);
  HomeBinding().dependencies();
  await controller.load();
  final aj = Get.put(AjController(), permanent: true);
  await aj.load();
  // Create HomeController before first frame: its onInit sets Rx values,
  // which must not happen during HomeView build (red error on phone).
  Get.find<HomeController>();
  await NotificationService.instance.init();
  await controller.refreshPermissionState();
  await controller.rescheduleNotifications();
  runApp(const FalahApp());
}

/// Flat list cards everywhere (More, Quran, Dua, Hadith, Important Amal,
/// prayer list): elevation 0 with a subtle border instead of shadow,
/// per Rakib's request.
CardThemeData flatCardTheme(ColorScheme scheme) => CardThemeData(
  elevation: 0,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    side: BorderSide(color: scheme.outlineVariant),
  ),
);

class FalahApp extends StatelessWidget {
  const FalahApp({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    final lightScheme = ColorScheme.fromSeed(seedColor: green);
    final darkScheme = ColorScheme.fromSeed(
      seedColor: green,
      brightness: Brightness.dark,
    );
    final light = ThemeData(
      useMaterial3: true,
      colorScheme: lightScheme,
      cardTheme: flatCardTheme(lightScheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
    );
    final dark = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: darkScheme,
      cardTheme: flatCardTheme(darkScheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF063D27),
        foregroundColor: Colors.white,
      ),
    );
    return GetMaterialApp(
      title: 'Falah',
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: c.bangla.value ? const Locale('bn') : const Locale('en'),
      fallbackLocale: const Locale('en'),
      theme: light,
      darkTheme: dark,
      themeMode: c.dark.value ? ThemeMode.dark : ThemeMode.light,
      home: const SplashGate(),
    );
  }
}

/// Full-screen splash: Rakib's Falah logo image fills the whole Scaffold.
/// Sized explicitly from MediaQuery (v18) so it covers every phone size
/// edge to edge instead of sitting as a small centred image.
class SplashView extends StatelessWidget {
  const SplashView({super.key});
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF02401F),
      body: Image(
        image: const AssetImage('assets/splash.jpg'),
        width: size.width,
        height: size.height,
        fit: BoxFit.cover,
      ),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _done = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Parse the Quran ayah data in a background isolate while the splash
    // shows, so the Quran tab opens instantly with no progress spinner.
    unawaited(QuranData.preload());
    _timer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_done) return const SplashView();
    return Obx(
      () => Get.find<AjController>().onboardingDone.value
          ? const Shell()
          : const OnboardingView(),
    );
  }
}
