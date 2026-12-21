import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/widgets/home_scenes.dart';

/// Premium glass AppBar + animated scene theme on EVERY screen (v15).
/// The selected scene (Settings -> App theme / background) paints behind
/// all screens, its accent colours the AppBar, cards and bottom
/// navigation, and changing it applies everywhere immediately.

HomeScene currentScene() =>
    homeScenes[Get.find<AppController>().homeScene.value.clamp(
      0,
      homeScenes.length - 1,
    )];

Color sceneAccent() => currentScene().accent;

/// Settings gear in a glass circle (premium AppBar action).
class PremiumSettingsButton extends StatelessWidget {
  const PremiumSettingsButton({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      Get.find<AppController>().bangla.value;
      final accent = sceneAccent();
      return Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Material(
          color: Colors.white.withValues(alpha: 0.14),
          shape: CircleBorder(
            side: BorderSide(color: accent.withValues(alpha: 0.65)),
          ),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 21),
            tooltip: 'settings'.tr,
            onPressed: onPressed,
          ),
        ),
      );
    });
  }
}

/// Glass gradient AppBar: scene colours, gold/accent hairline, logo
/// medallion, bold title. Used on every screen.
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PremiumAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.showLogo = true,
  });

  final Widget title;
  final List<Widget> actions;
  final bool showLogo;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 6);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final scene = currentScene();
      final accent = scene.accent;
      return AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: showLogo ? 4 : null,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scene.colors.first.withValues(alpha: 0.72),
                    scene.colors[1].withValues(alpha: 0.55),
                    accent.withValues(alpha: 0.28),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: accent.withValues(alpha: 0.85),
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLogo) ...[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 1.6),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const ClipOval(
                  child: Image(
                    image: AssetImage('assets/app_logo.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: title,
              ),
            ),
          ],
        ),
        actions: actions,
      );
    });
  }
}

/// Scaffold with the animated scene behind the whole screen and glass
/// content styling so text/cards stay readable on every theme.
class ThemedScaffold extends StatelessWidget {
  const ThemedScaffold({
    super.key,
    required this.appBar,
    required this.body,
    this.floatingActionButton,
  });

  final PreferredSizeWidget appBar;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Obx(() {
      final sceneIndex = app.homeScene.value;
      final accent =
          homeScenes[sceneIndex.clamp(0, homeScenes.length - 1)].accent;
      final base = Theme.of(context);
      final scheme = ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
      );
      final glassTheme = base.copyWith(
        colorScheme: scheme,
        scaffoldBackgroundColor: Colors.transparent,
        cardTheme: CardThemeData(
          color: Colors.black.withValues(alpha: 0.42),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.20)),
          ),
        ),
        listTileTheme: const ListTileThemeData(
          textColor: Colors.white,
          iconColor: Colors.white70,
        ),
        dividerTheme: DividerThemeData(
          color: Colors.white.withValues(alpha: 0.22),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.35),
          hintStyle: const TextStyle(color: Colors.white60),
          labelStyle: const TextStyle(color: Colors.white70),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: accent, width: 1.6),
          ),
        ),
        chipTheme: base.chipTheme.copyWith(
          backgroundColor: Colors.black.withValues(alpha: 0.35),
          labelStyle: const TextStyle(color: Colors.white),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        textTheme: base.textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? accent : Colors.white70,
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? accent.withValues(alpha: 0.45)
                : Colors.white24,
          ),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: accent,
          thumbColor: accent,
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: const WidgetStatePropertyAll(Colors.white),
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? accent.withValues(alpha: 0.55)
                  : Colors.black.withValues(alpha: 0.30),
            ),
            side: WidgetStatePropertyAll(
              BorderSide(color: Colors.white.withValues(alpha: 0.30)),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.black,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.black,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: accent),
        ),
      );
      return Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: appBar,
        floatingActionButton: floatingActionButton,
        body: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedHomeBackground(sceneIndex: sceneIndex),
            Theme(
              data: glassTheme,
              child: Padding(
                padding: EdgeInsets.only(
                  top:
                      MediaQuery.paddingOf(context).top +
                      appBar.preferredSize.height,
                ),
                child: body,
              ),
            ),
          ],
        ),
      );
    });
  }
}
