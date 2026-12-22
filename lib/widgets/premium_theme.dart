import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/widgets/home_scenes.dart';

/// Premium glass AppBar + animated scene theme (v16).
/// The selected scene paints behind every screen except Quran (plain
/// dark, white text for reading), its accent colours the AppBar, cards
/// and bottom navigation, and changing it applies immediately.

HomeScene currentScene() =>
    homeScenes[Get.find<AppController>().homeScene.value.clamp(
      0,
      homeScenes.length - 1,
    )];

Color sceneAccent() => currentScene().accent;

/// Glass-circle AppBar action (theme palette / settings gear).
class PremiumActionButton extends StatelessWidget {
  const PremiumActionButton({
    super.key,
    required this.icon,
    required this.tooltipKey,
    required this.onPressed,
    this.plain = false,
  });
  final IconData icon;
  final String tooltipKey;
  final VoidCallback onPressed;

  /// Plain (Quran) styling: no scene accent, white on dark.
  final bool plain;
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      Get.find<AppController>().bangla.value;
      final accent = plain ? Colors.white70 : sceneAccent();
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Material(
          color: Colors.white.withValues(alpha: 0.14),
          shape: CircleBorder(
            side: BorderSide(color: accent.withValues(alpha: 0.65)),
          ),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            icon: Icon(icon, color: Colors.white, size: 21),
            tooltip: tooltipKey.tr,
            onPressed: onPressed,
          ),
        ),
      );
    });
  }
}

/// Settings gear in a glass circle (premium AppBar action).
class PremiumSettingsButton extends StatelessWidget {
  const PremiumSettingsButton({
    super.key,
    required this.onPressed,
    this.plain = false,
  });
  final VoidCallback onPressed;
  final bool plain;
  @override
  Widget build(BuildContext context) => PremiumActionButton(
    icon: Icons.settings,
    tooltipKey: 'settings',
    onPressed: onPressed,
    plain: plain,
  );
}

/// Theme palette button beside the settings gear: opens the
/// 15-theme picker.
class PremiumThemeButton extends StatelessWidget {
  const PremiumThemeButton({
    super.key,
    required this.onPressed,
    this.plain = false,
  });
  final VoidCallback onPressed;
  final bool plain;
  @override
  Widget build(BuildContext context) => PremiumActionButton(
    icon: Icons.palette,
    tooltipKey: 'home_scene',
    onPressed: onPressed,
    plain: plain,
  );
}

/// Glass gradient AppBar: scene colours, accent hairline, bold title
/// (no logo image, v16). [plain] = Quran: solid dark, white text.
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PremiumAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.plain = false,
  });

  final Widget title;
  final List<Widget> actions;

  /// Quran styling: plain dark background, white text, no scene.
  final bool plain;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 6);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Read an Rx synchronously so Obx tracks it (plain ignores scene).
      Get.find<AppController>().bangla.value;
      final scene = plain ? null : currentScene();
      final accent = scene?.accent ?? Colors.white24;
      return AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              decoration: BoxDecoration(
                color: plain ? const Color(0xFF101613) : null,
                gradient: plain
                    ? null
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          scene!.colors.first.withValues(alpha: 0.72),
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
        title: DefaultTextStyle(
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
        actions: actions,
      );
    });
  }
}

/// Scaffold with the animated scene behind the screen and glass content
/// styling. [plain] (Quran) removes the scene: solid dark background,
/// white text, flat cards.
class ThemedScaffold extends StatelessWidget {
  const ThemedScaffold({
    super.key,
    required this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.plain = false,
  });

  final PreferredSizeWidget appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Obx(() {
      app.bangla.value; // tracked even when plain (scene ignored)
      final sceneIndex = app.homeScene.value;
      final accent = plain
          ? const Color(0xFFC9A227)
          : homeScenes[sceneIndex.clamp(0, homeScenes.length - 1)].accent;
      final base = Theme.of(context);
      final scheme = ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
      );
      final glassTheme = base.copyWith(
        colorScheme: scheme,
        scaffoldBackgroundColor: plain
            ? const Color(0xFF101613)
            : Colors.transparent,
        cardTheme: CardThemeData(
          color: plain
              ? const Color(0xFF171D1A)
              : Colors.black.withValues(alpha: 0.42),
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
        backgroundColor: plain ? const Color(0xFF101613) : Colors.transparent,
        appBar: appBar,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (!plain) AnimatedHomeBackground(sceneIndex: sceneIndex),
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
