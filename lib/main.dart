import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app_controller.dart';
import 'home_controller.dart';
import 'notification_service.dart';
import 'translations.dart';
import 'views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('bn');
  await initializeDateFormatting('en');
  final controller = Get.put(AppController(), permanent: true);
  HomeBinding().dependencies();
  await controller.load();
  // Create HomeController before first frame: its onInit sets Rx values,
  // which must not happen during HomeView build (red error on phone).
  Get.find<HomeController>();
  await NotificationService.instance.init();
  await controller.refreshPermissionState();
  await controller.rescheduleNotifications();
  runApp(const FalahApp());
}

class FalahApp extends StatelessWidget {
  const FalahApp({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    final light = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: green),
      appBarTheme: const AppBarTheme(
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
    );
    final dark = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        brightness: Brightness.dark,
      ),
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

/// Full-screen splash: the launch image fills the whole Scaffold
/// (edge to edge, BoxFit.cover) instead of a small centred icon.
class SplashView extends StatelessWidget {
  const SplashView({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0B5D3B),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: AssetImage('assets/splash.png'), fit: BoxFit.cover),
        ],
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
  Widget build(BuildContext context) =>
      _done ? const Shell() : const SplashView();
}
